import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/errors/app_exception.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/api/paperless_api.dart';
import '../../data/api/sso_discovery.dart';
import '../../data/api/tls.dart';
import '../../domain/models/server.dart';
import '../../domain/models/sso.dart';
import '../../domain/models/tls_config.dart';
import '../../services/platform_integration.dart';
import '../../shared/widgets/expressive_list.dart';
import '../../shared/widgets/states.dart';
import '../lock/app_lock_controller.dart';
import '../settings/tls_settings.dart';
import 'sso_login_page.dart';

enum _AuthMethod { token, password }

/// Connects a Paperless-ngx server: first-run setup, adding another profile,
/// and editing an existing profile (URL / credentials).
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.addingProfile = false, this.editing});

  final bool addingProfile;
  final ServerProfile? editing;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late final _url = TextEditingController(text: widget.editing?.baseUrl ?? '');
  late final _name = TextEditingController(text: widget.editing?.name ?? '');
  final _token = TextEditingController();
  late final _username = TextEditingController(text: widget.editing?.username ?? '');
  final _password = TextEditingController();
  _AuthMethod _method = _AuthMethod.password;
  LoginOptions _options = const LoginOptions();
  bool _discovering = false;
  Timer? _discoverTimer;
  int _discoverSeq = 0;
  bool _obscure = true;
  bool _busy = false;
  ServerInfo? _tested;
  Object? _error;
  TlsConfig _tls = TlsConfig.none;
  bool _tlsExpanded = false;

  bool get _editing => widget.editing != null;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) {
      ref.read(profileRepositoryProvider).tls(editing.id).then((tls) {
        if (mounted && _tls.isEmpty) {
          setState(() {
            _tls = tls;
            _tlsExpanded = !tls.isEmpty;
          });
        }
      });
    }
  }

  /// Runs [action] with the current TLS settings. When the server's
  /// certificate is not trusted, asks the user whether to trust it (showing
  /// its fingerprint) and retries.
  Future<T> _withTrust<T>(Future<T> Function(TlsConfig tls, CertificateCapture capture) action) async {
    while (true) {
      final capture = CertificateCapture();
      try {
        return await action(_tls, capture);
      } catch (e) {
        final cert = capture.last;
        if (cert == null || !mounted) rethrow;
        setState(() => _busy = false);
        final trusted = await showTrustCertificateDialog(context, cert);
        if (!trusted || !mounted) rethrow;
        setState(() {
          _busy = true;
          _tls = _tls.withTrusted(cert.fingerprint);
          _tlsExpanded = true;
        });
        _scheduleDiscovery();
      }
    }
  }

  @override
  void dispose() {
    _discoverTimer?.cancel();
    for (final c in [_url, _name, _token, _username, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Looks up the server's login options (SSO providers) shortly after the
  /// address was typed. Failures simply mean "no SSO".
  void _scheduleDiscovery() {
    _discoverTimer?.cancel();
    final seq = ++_discoverSeq;
    if (_validateUrl(_url.text) != null) {
      setState(() {
        _options = const LoginOptions();
        _discovering = false;
      });
      return;
    }
    _discoverTimer = Timer(const Duration(milliseconds: 800), () async {
      if (!mounted) return;
      setState(() => _discovering = true);
      final options = await ref.read(ssoDiscoveryProvider)(_url.text, _tls);
      if (!mounted || seq != _discoverSeq) return;
      setState(() {
        _options = options;
        _discovering = false;
        if (!options.passwordLoginEnabled) _method = _AuthMethod.token;
      });
    });
  }

  Future<void> _signInWithSso(SsoProvider provider) async {
    final baseUrl = normalizeServerUrl(_url.text);
    // The Flutter WebView cannot present client certificates or check an
    // own CA, so those servers use the native sign-in.
    if (PlatformIntegration.isAndroid &&
        (_tls.hasAnyClientCertificate || _tls.hasCaCertificate || !_tls.trustSystemCertificates)) {
      final message = await ref
          .read(appLockProvider.notifier)
          .withoutLocking(
            () => PlatformIntegration.ssoLogin(baseUrl: baseUrl, loginPath: provider.loginPath, tls: _tls),
          );
      if (message == null || !mounted) return;
      final result = parseSsoMessage(message);
      if (result.token != null) {
        await _connect(tokenOverride: result.token);
      } else if (result.error != 'cancelled') {
        showSnack(context, context.l10n.ssoFailed(result.error ?? '?'));
      }
      return;
    }
    final token = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => SsoLoginPage(baseUrl: normalizeServerUrl(_url.text), provider: provider, tls: _tls),
      ),
    );
    if (token != null && mounted) await _connect(tokenOverride: token);
  }

  Future<(String, ServerInfo)> _authenticate({String? tokenOverride}) async {
    final url = normalizeServerUrl(_url.text);
    return _withTrust((tls, capture) async {
      final token =
          tokenOverride ??
          (_method == _AuthMethod.token
              ? _token.text.trim()
              : await PaperlessApi.obtainToken(
                  url,
                  username: _username.text.trim(),
                  password: _password.text,
                  tls: tls,
                  capture: capture,
                ));
      final info = await PaperlessApi.probe(url, token: token, tls: tls, capture: capture);
      return (token, info);
    });
  }

  Future<void> _test() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _tested = null;
    });
    try {
      final (_, info) = await _authenticate();
      if (mounted) setState(() => _tested = info);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connect({String? tokenOverride}) async {
    final valid = tokenOverride == null ? _formKey.currentState!.validate() : _validateUrl(_url.text) == null;
    if (!valid) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final (token, info) = await _authenticate(tokenOverride: tokenOverride);
      final url = normalizeServerUrl(_url.text);
      final name = _name.text.trim().isEmpty ? Uri.parse(url).host : _name.text.trim();
      final repo = ref.read(profileRepositoryProvider);
      final session = ref.read(sessionProvider.notifier);
      if (_editing) {
        await repo.update(widget.editing!.id, name: name, baseUrl: url, token: token, info: info, tls: _tls);
        if (ref.read(sessionProvider)?.profileId == widget.editing!.id) await session.reload();
      } else {
        final profile = await repo.create(name: name, baseUrl: url, token: token, info: info, tls: _tls);
        await session.activate(profile);
      }
      if (!mounted) return;
      _password.clear();
      if (_editing || widget.addingProfile) {
        context.pop();
      }
      // First run: the router redirects to the start page automatically.
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _validateUrl(String? value) {
    final l = context.l10n;
    final text = value?.trim() ?? '';
    if (text.isEmpty) return l.fieldRequired;
    final uri = Uri.tryParse(normalizeServerUrl(text));
    if (uri == null || uri.host.isEmpty || !(uri.scheme == 'http' || uri.scheme == 'https')) return l.invalidUrl;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final insecure = normalizeServerUrl(_url.text).startsWith('http://');
    final showBack = widget.addingProfile || _editing;

    final background = settingsBackground(scheme);

    final urlSection = _Section(
      title: l.serverSection,
      icon: Icons.dns_outlined,
      children: [
        TextFormField(
          controller: _url,
          keyboardType: TextInputType.url,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.url],
          decoration: InputDecoration(
            labelText: l.serverUrl,
            hintText: 'https://paperless.example.com',
            prefixIcon: const Icon(Icons.link),
          ),
          validator: _validateUrl,
          onChanged: (_) {
            setState(() => _tested = null);
            _scheduleDiscovery();
          },
        ),
        if (_options.hasSso || _discovering) ...[
          const SizedBox(height: Insets.md),
          _SsoCard(options: _options, discovering: _discovering, busy: _busy, onSignIn: _signInWithSso),
        ],
        if (insecure) ...[
          const SizedBox(height: Insets.sm),
          _Hint(icon: Icons.warning_amber_rounded, text: l.httpWarning, color: scheme.error),
        ],
      ],
    );

    final signInSection = _Section(
      title: l.signIn,
      icon: Icons.login,
      children: [
        SegmentedButton<_AuthMethod>(
          segments: [
            if (_options.passwordLoginEnabled)
              ButtonSegment(
                value: _AuthMethod.password,
                label: Text(l.authPassword),
                icon: const Icon(Icons.person_outline),
              ),
            ButtonSegment(value: _AuthMethod.token, label: Text(l.authToken), icon: const Icon(Icons.key)),
          ],
          selected: {_method},
          onSelectionChanged: (s) => setState(() {
            _method = s.first;
            _tested = null;
          }),
        ),
        const SizedBox(height: Insets.lg),
        if (_method == _AuthMethod.token) ...[
          TextFormField(
            controller: _token,
            obscureText: _obscure,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: l.apiToken,
              prefixIcon: const Icon(Icons.key_outlined),
              suffixIcon: IconButton(
                tooltip: _obscure ? l.show : l.hide,
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) => (v?.trim().isEmpty ?? true) ? l.fieldRequired : null,
          ),
          const SizedBox(height: Insets.sm),
          _Hint(icon: Icons.info_outline, text: l.apiTokenHint),
        ] else ...[
          TextFormField(
            controller: _username,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username],
            decoration: InputDecoration(labelText: l.username, prefixIcon: const Icon(Icons.person_outline)),
            validator: (v) => (v?.trim().isEmpty ?? true) ? l.fieldRequired : null,
          ),
          const SizedBox(height: Insets.md),
          TextFormField(
            controller: _password,
            obscureText: _obscure,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => _connect(),
            decoration: InputDecoration(
              labelText: l.password,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _obscure ? l.show : l.hide,
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) => (v?.isEmpty ?? true) ? l.fieldRequired : null,
          ),
          const SizedBox(height: Insets.sm),
          _Hint(icon: Icons.shield_outlined, text: l.passwordNotStoredHint),
        ],
      ],
    );

    final optionalSection = _Section(
      title: l.optional,
      icon: Icons.tune,
      children: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l.profileNameOptional, prefixIcon: const Icon(Icons.label_outline)),
        ),
        const SizedBox(height: Insets.xs),
        _CertificatesSection(
          expanded: _tlsExpanded,
          onExpand: (v) => setState(() => _tlsExpanded = v),
          tls: _tls,
          serverUrl: _url.text,
          onChanged: (v) {
            setState(() {
              _tls = v;
              _tested = null;
            });
            _scheduleDiscovery();
          },
        ),
      ],
    );

    final form = AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!showBack) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: ClipRRect(
                  borderRadius: Radii.all(Radii.lg),
                  child: Image.asset('assets/images/app_icon.png', width: 64, height: 64),
                ),
              ),
              const SizedBox(height: Insets.xl),
              Text(l.welcomeTitle, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: Insets.sm),
              Text(l.welcomeMessage, style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: Insets.xl),
            ] else ...[
              Text(l.welcomeMessage, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: Insets.lg),
            ],
            urlSection,
            const SizedBox(height: Insets.md),
            signInSection,
            const SizedBox(height: Insets.md),
            optionalSection,
            AnimatedSwitcher(
              duration: Motion.of(context, Motion.medium),
              child: _error != null
                  ? Padding(
                      key: const ValueKey('error'),
                      padding: const EdgeInsets.only(top: Insets.md),
                      child: _ResultBox(
                        icon: Icons.error_outline,
                        color: scheme.errorContainer,
                        onColor: scheme.onErrorContainer,
                        title: l.connectionFailed,
                        message: _errorText(l, _error!),
                      ),
                    )
                  : _tested != null
                  ? Padding(
                      key: const ValueKey('ok'),
                      padding: const EdgeInsets.only(top: Insets.md),
                      child: _ResultBox(
                        icon: Icons.check_circle_outline,
                        color: scheme.primaryContainer,
                        onColor: scheme.onPrimaryContainer,
                        title: l.connectionOk,
                        message: l.connectionDetails(
                          _tested!.serverVersion ?? '?',
                          _tested!.negotiatedApiVersion,
                          _tested!.username ?? '?',
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: Insets.xl),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              onPressed: _busy ? null : _connect,
              child: _busy
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Text(_editing ? l.save : l.connect),
            ),
            const SizedBox(height: Insets.sm),
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _busy ? null : _test,
              icon: const Icon(Icons.network_check),
              label: Text(l.testConnection),
            ),
          ],
        ),
      ),
    );

    Widget constrained(Widget child) => Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: child),
    );

    if (!showBack) {
      return Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, Insets.xl),
            child: constrained(form),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        slivers: [
          AppBarTheme(
            data: AppBarThemeData(
              backgroundColor: background,
              scrolledUnderElevation: 0,
              centerTitle: false,
              systemOverlayStyle: theme.appBarTheme.systemOverlayStyle,
            ),
            child: SliverAppBar.large(title: Text(_editing ? l.editServer : l.addServer)),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, MediaQuery.paddingOf(context).bottom + Insets.xl),
            sliver: SliverToBoxAdapter(child: constrained(form)),
          ),
        ],
      ),
    );
  }

  String _errorText(AppLocalizations l, Object error) {
    final e = AppException.from(error);
    if (e.kind == AppErrorKind.unauthorized) {
      return _method == _AuthMethod.password ? l.errorWrongCredentials : l.errorUnauthorized;
    }
    if (e.kind == AppErrorKind.notFound) return l.errorNotPaperless;
    return errorMessage(l, e);
  }
}

/// Collapsible certificate settings (mutual TLS, own CA, trusted
/// certificates) on the setup screen.
class _CertificatesSection extends StatelessWidget {
  const _CertificatesSection({
    required this.expanded,
    required this.onExpand,
    required this.tls,
    required this.onChanged,
    required this.serverUrl,
  });

  final String serverUrl;
  final bool expanded;
  final ValueChanged<bool> onExpand;
  final TlsConfig tls;
  final ValueChanged<TlsConfig> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final count =
        (tls.hasAnyClientCertificate ? 1 : 0) + (tls.hasCaCertificate ? 1 : 0) + tls.trustedFingerprints.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.verified_user_outlined),
          title: Text(l.certificates),
          subtitle: Text(count == 0 ? l.certificatesSubtitle : l.certificatesConfigured(count)),
          trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          onTap: () => onExpand(!expanded),
        ),
        AnimatedSize(
          duration: Motion.of(context, Motion.medium),
          alignment: Alignment.topCenter,
          child: expanded
              ? TlsEditor(value: tls, onChanged: onChanged, dense: true, serverUrl: serverUrl)
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Shown when the server offers single sign-on.
class _SsoCard extends StatelessWidget {
  const _SsoCard({required this.options, required this.discovering, required this.busy, required this.onSignIn});

  final LoginOptions options;
  final bool discovering;
  final bool busy;
  final ValueChanged<SsoProvider> onSignIn;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedSize(
      duration: Motion.of(context, Motion.medium),
      child: Container(
        padding: const EdgeInsets.all(Insets.lg),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer.withValues(alpha: 0.5),
          borderRadius: Radii.all(Radii.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.verified_user_outlined, size: 20, color: scheme.primary),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    discovering && !options.hasSso ? l.ssoChecking : l.ssoAvailable,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (discovering) const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ),
            if (options.hasSso) ...[
              const SizedBox(height: Insets.md),
              for (final p in options.ssoProviders)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.sm),
                  child: FilledButton.tonalIcon(
                    onPressed: busy ? null : () => onSignIn(p),
                    icon: const Icon(Icons.login),
                    label: Text(l.ssoSignInWith(p.name)),
                  ),
                ),
              Text(
                options.passwordLoginEnabled ? l.ssoHint : l.ssoOnlyHint,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: c),
        ),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c)),
        ),
      ],
    );
  }
}

class _ResultBox extends StatelessWidget {
  const _ResultBox({
    required this.icon,
    required this.color,
    required this.onColor,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final Color onColor;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(Insets.lg),
        decoration: BoxDecoration(color: color, borderRadius: Radii.all(Radii.md)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: onColor),
            const SizedBox(width: Insets.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(color: onColor)),
                  const SizedBox(height: 2),
                  SelectableText(message, style: theme.textTheme.bodySmall?.copyWith(color: onColor)),
                ],
              ),
            ),
            IconButton(
              tooltip: context.l10n.copy,
              icon: Icon(Icons.copy, size: 18, color: onColor),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: message));
                showSnack(context, context.l10n.copied);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// A titled card on the setup screen.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.icon, required this.children});

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: settingsCardColor(scheme),
      shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.xl)),
      child: Padding(
        padding: const EdgeInsets.all(Insets.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: scheme.primary),
                const SizedBox(width: Insets.sm),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: Insets.md),
            ...children,
          ],
        ),
      ),
    );
  }
}
