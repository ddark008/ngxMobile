import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/api/paperless_api.dart';
import '../../data/api/tls.dart';
import '../../domain/models/server.dart';
import '../../domain/models/tls_config.dart';
import '../../services/platform_integration.dart';
import '../../shared/widgets/states.dart';
import '../lock/app_lock_controller.dart';
import 'settings_widgets.dart';

/// Edits a [TlsConfig]: client certificate (mutual TLS), own CA and trusted
/// server certificates. Used on the setup screen and per server profile.
class TlsEditor extends ConsumerWidget {
  const TlsEditor({super.key, required this.value, required this.onChanged, this.dense = false, this.serverUrl});

  final TlsConfig value;

  /// Server address, shown to the user in Android's certificate chooser.
  final String? serverUrl;
  final ValueChanged<TlsConfig> onChanged;

  /// Without section headers (inside the setup form).
  final bool dense;

  Future<({Uint8List bytes, String name})?> _pick(WidgetRef ref) async {
    final result = await ref
        .read(appLockProvider.notifier)
        .withoutLocking(() => FilePicker.pickFiles(type: FileType.any));
    final file = result.firstOrNull;
    if (file == null) return null;
    // Certificates are small; refuse anything that is clearly not one.
    if ((await file.length() ?? 0) > 1024 * 1024) return null;
    final bytes = await file.readAsBytes();
    return bytes.isEmpty ? null : (bytes: bytes, name: file.name);
  }

  /// File import or – on Android – a certificate from the system store.
  Future<void> _chooseClient(BuildContext context, WidgetRef ref) async {
    if (!PlatformIntegration.isAndroid) return _pickClient(context, ref);
    final l = context.l10n;
    final source = await showModalBottomSheet<String>(
      useRootNavigator: true,
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_open_outlined),
              title: Text(l.clientCertificateFromFile),
              subtitle: Text(l.clientCertificateFromFileSubtitle),
              onTap: () => Navigator.pop(context, 'file'),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: Text(l.clientCertificateFromSystem),
              subtitle: Text(l.clientCertificateFromSystemSubtitle),
              onTap: () => Navigator.pop(context, 'system'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (source == 'file') return _pickClient(context, ref);
    if (source != 'system') return;
    await _chooseFromKeyChain(context, ref);
  }

  /// Android's certificate chooser. When it returns nothing – no usable
  /// certificate installed, or the dialog was cancelled – the user learns why
  /// and can install a certificate file into the Android store right away.
  Future<void> _chooseFromKeyChain(BuildContext context, WidgetRef ref, {bool afterInstall = false}) async {
    final l = context.l10n;
    final uri = Uri.tryParse(normalizeServerUrl(serverUrl ?? ''));
    final hasHost = uri != null && uri.host.isNotEmpty;
    final alias = await ref
        .read(appLockProvider.notifier)
        .withoutLocking(
          () => PlatformIntegration.chooseKeyChainAlias(
            host: hasHost ? uri.host : null,
            port: hasHost ? (uri.hasPort ? uri.port : 443) : null,
            current: value.keyChainAlias,
          ),
        );
    if (alias != null && alias.isNotEmpty) {
      onChanged(value.withoutClientCertificate().copyWith(keyChainAlias: alias));
      if (context.mounted) showSnack(context, l.clientCertificateSystem(alias));
      return;
    }
    if (!context.mounted) return;
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.phone_android),
        title: Text(l.keyChainNothingChosenTitle),
        content: SingleChildScrollView(child: Text(l.keyChainNothingChosenMessage)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
          if (!afterInstall) TextButton(onPressed: () => Navigator.pop(context, 'retry'), child: Text(l.retry)),
          FilledButton(onPressed: () => Navigator.pop(context, 'install'), child: Text(l.keyChainInstall)),
        ],
      ),
    );
    if (!context.mounted || action == null) return;
    if (action == 'retry') return _chooseFromKeyChain(context, ref, afterInstall: true);
    final picked = await _pick(ref);
    if (picked == null || !context.mounted) return;
    final installed = await ref
        .read(appLockProvider.notifier)
        .withoutLocking(
          () => PlatformIntegration.installKeyChainCertificate(
            pkcs12: picked.bytes,
            name: picked.name.replaceAll(RegExp(r'\.(p12|pfx)$', caseSensitive: false), ''),
          ),
        );
    if (!context.mounted) return;
    if (!installed) {
      showSnack(context, l.keyChainInstallFailed);
      return;
    }
    await _chooseFromKeyChain(context, ref, afterInstall: true);
  }

  Future<void> _pickClient(BuildContext context, WidgetRef ref) async {
    final picked = await _pick(ref);
    if (picked == null || !context.mounted) return;
    // Unencrypted PEM bundles need no password.
    String? password;
    if (validateClientCertificate(picked.bytes, null) != null) {
      password = await showDialog<String>(
        context: context,
        builder: (_) => _CertificatePasswordDialog(name: picked.name, bytes: picked.bytes),
      );
      if (password == null) return;
    }
    onChanged(
      value.withoutClientCertificate().copyWith(
        clientCertificate: picked.bytes,
        clientCertificatePassword: password,
        clientCertificateName: picked.name,
      ),
    );
  }

  Future<void> _pickCa(BuildContext context, WidgetRef ref) async {
    final picked = await _pick(ref);
    if (picked == null || !context.mounted) return;
    final error = validateCaCertificate(picked.bytes);
    if (error != null) {
      showErrorSnack(context, error);
      return;
    }
    onChanged(value.copyWith(caCertificate: picked.bytes, caCertificateName: picked.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    Widget removeButton(VoidCallback onPressed) =>
        IconButton(tooltip: l.remove, icon: const Icon(Icons.delete_outline), onPressed: onPressed);

    final clientTile = ListTile(
      contentPadding: dense ? EdgeInsets.zero : null,
      leading: dense ? const Icon(Icons.badge_outlined) : const SettingsIcon(Icons.badge_outlined),
      title: Text(l.clientCertificate),
      subtitle: Text(
        value.usesKeyChain
            ? l.clientCertificateSystem(value.keyChainAlias!)
            : value.hasClientCertificate
            ? (value.clientCertificateName ?? l.configured)
            : l.clientCertificateNone,
      ),
      onTap: () => _chooseClient(context, ref),
      trailing: value.hasAnyClientCertificate ? removeButton(() => onChanged(value.withoutClientCertificate())) : null,
    );
    final caTile = ListTile(
      contentPadding: dense ? EdgeInsets.zero : null,
      leading: dense ? const Icon(Icons.account_balance_outlined) : const SettingsIcon(Icons.account_balance_outlined),
      title: Text(l.caCertificate),
      subtitle: Text(value.hasCaCertificate ? (value.caCertificateName ?? l.configured) : l.caCertificateNone),
      onTap: () => _pickCa(context, ref),
      trailing: value.hasCaCertificate ? removeButton(() => onChanged(value.withoutCaCertificate())) : null,
    );
    final systemTile = SwitchListTile(
      contentPadding: dense ? EdgeInsets.zero : null,
      secondary: dense ? const Icon(Icons.public) : const SettingsIcon(Icons.public),
      title: Text(l.trustSystemCertificates),
      subtitle: Text(value.trustSystemCertificates ? l.trustSystemCertificatesOn : l.trustSystemCertificatesOff),
      value: value.trustSystemCertificates,
      onChanged: (v) => onChanged(value.copyWith(trustSystemCertificates: v)),
    );
    const verified = Icon(Icons.verified_outlined);
    final trustedTiles = [
      if (value.trustedFingerprints.isEmpty)
        ListTile(
          contentPadding: dense ? EdgeInsets.zero : null,
          leading: dense ? verified : const SettingsIcon(Icons.verified_outlined),
          title: Text(l.trustedCertificatesNone),
        ),
      for (final fp in value.trustedFingerprints)
        ListTile(
          contentPadding: dense ? EdgeInsets.zero : null,
          leading: dense ? verified : const SettingsIcon(Icons.verified_outlined),
          title: Text(l.certificateFingerprint),
          subtitle: Text(fp, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          trailing: removeButton(
            () => onChanged(
              value.copyWith(trustedFingerprints: value.trustedFingerprints.where((f) => f != fp).toList()),
            ),
          ),
        ),
    ];

    if (!dense) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsGroup(
            title: l.clientCertificate,
            tone: SettingsTone.violet,
            footer: l.clientCertificateHint,
            children: [clientTile],
          ),
          SettingsGroup(
            title: l.caCertificate,
            tone: SettingsTone.teal,
            footer: l.caCertificateHint,
            children: [caTile, systemTile],
          ),
          SettingsGroup(
            title: l.trustedCertificates,
            tone: SettingsTone.green,
            footer: l.trustedCertificatesHint,
            children: trustedTiles,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        clientTile,
        Text(l.clientCertificateHint, style: hint),
        const SizedBox(height: Insets.sm),
        caTile,
        Text(l.caCertificateHint, style: hint),
        systemTile,
        const SizedBox(height: Insets.sm),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm),
          child: Text(l.trustedCertificates, style: theme.textTheme.titleSmall),
        ),
        ...trustedTiles,
        Text(l.trustedCertificatesHint, style: hint),
      ],
    );
  }
}

class _CertificatePasswordDialog extends StatefulWidget {
  const _CertificatePasswordDialog({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  @override
  State<_CertificatePasswordDialog> createState() => _CertificatePasswordDialogState();
}

class _CertificatePasswordDialogState extends State<_CertificatePasswordDialog> {
  final _controller = TextEditingController();
  String? _error;
  bool _obscure = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final error = validateClientCertificate(widget.bytes, _controller.text);
    if (error != null) {
      setState(() => _error = context.l10n.certificateInvalid);
      return;
    }
    Navigator.pop(context, _controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      icon: const Icon(Icons.badge_outlined),
      title: Text(l.certificatePasswordTitle(widget.name)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        obscureText: _obscure,
        autocorrect: false,
        enableSuggestions: false,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l.certificatePassword,
          errorText: _error,
          errorMaxLines: 3,
          suffixIcon: IconButton(
            tooltip: _obscure ? l.show : l.hide,
            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: _submit, child: Text(l.ok)),
      ],
    );
  }
}

/// Asks whether a server certificate that failed validation should be
/// trusted. Shows subject, issuer, validity and the SHA-256 fingerprint.
Future<bool> showTrustCertificateDialog(BuildContext context, CertificateInfo cert) async {
  final l = context.l10n;
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  String date(DateTime? d) => formatDate(context, d);

  Widget row(String label, String value, {bool mono = false}) => Padding(
    padding: const EdgeInsets.only(top: Insets.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
        SelectableText(value, style: mono ? const TextStyle(fontFamily: 'monospace', fontSize: 12) : null),
      ],
    ),
  );

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(Icons.gpp_maybe_outlined, color: scheme.error),
      title: Text(l.trustCertificateTitle),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.trustCertificateMessage(cert.host)),
            if (cert.selfSigned || cert.isExpired())
              Padding(
                padding: const EdgeInsets.only(top: Insets.md),
                child: Wrap(
                  spacing: Insets.sm,
                  children: [
                    if (cert.selfSigned) Chip(label: Text(l.certificateSelfSigned)),
                    if (cert.isExpired())
                      Chip(label: Text(l.certificateExpired), backgroundColor: scheme.errorContainer),
                  ],
                ),
              ),
            if (cert.subject != null) row(l.certificateSubject, cert.subject!),
            if (cert.issuer != null && !cert.selfSigned) row(l.certificateIssuer, cert.issuer!),
            row(l.certificateValidity, '${date(cert.validFrom)} – ${date(cert.validUntil)}'),
            row(l.certificateFingerprint, cert.fingerprint, mono: true),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: cert.fingerprint));
            showSnack(context, l.copied);
          },
          child: Text(l.copy),
        ),
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.trustCertificate)),
      ],
    ),
  );
  return result ?? false;
}

/// Certificates of an existing server profile.
class TlsSettingsPage extends ConsumerStatefulWidget {
  const TlsSettingsPage({super.key, required this.profile});

  final ServerProfile profile;

  @override
  ConsumerState<TlsSettingsPage> createState() => _TlsSettingsPageState();
}

class _TlsSettingsPageState extends ConsumerState<TlsSettingsPage> {
  TlsConfig? _original;
  TlsConfig _value = TlsConfig.none;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(profileRepositoryProvider).tls(widget.profile.id).then((tls) {
      if (mounted) {
        setState(() {
          _original = tls;
          _value = tls;
        });
      }
    });
  }

  /// Verifies the connection with the new settings, offers to trust an
  /// unknown certificate, then saves and reloads the session.
  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final repo = ref.read(profileRepositoryProvider);
      final token = await repo.token(widget.profile.id);
      var tls = _value;
      if (token != null) {
        while (true) {
          final capture = CertificateCapture();
          try {
            await PaperlessApi.probe(widget.profile.baseUrl, token: token, tls: tls, capture: capture);
            break;
          } catch (e) {
            final cert = capture.last;
            if (cert == null || !mounted) rethrow;
            if (!await showTrustCertificateDialog(context, cert)) return;
            tls = tls.withTrusted(cert.fingerprint);
            setState(() => _value = tls);
          }
        }
      }
      await repo.setTls(widget.profile.id, tls);
      if (ref.read(sessionProvider)?.profileId == widget.profile.id) {
        await ref.read(sessionProvider.notifier).reload();
      }
      _original = tls;
      if (mounted) {
        showSnack(context, l.certificatesSaved);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final loaded = _original != null;
    return SettingsScaffold(
      title: l.certificates,
      actions: [
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(Insets.lg),
            child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          )
        else
          TextButton(onPressed: loaded && _value != _original ? _save : null, child: Text(l.save)),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.md),
          child: Text(widget.profile.baseUrl, style: Theme.of(context).textTheme.bodySmall),
        ),
        if (loaded)
          TlsEditor(value: _value, onChanged: (v) => setState(() => _value = v), serverUrl: widget.profile.baseUrl),
      ],
    );
  }
}
