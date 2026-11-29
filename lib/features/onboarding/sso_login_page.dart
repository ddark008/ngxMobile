import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../../core/theme/tokens.dart';
import '../../data/api/sso_discovery.dart';
import '../../domain/models/sso.dart';
import '../../domain/models/tls_config.dart';

/// Signs in through the server's own single-sign-on page and returns the
/// user's Paperless-ngx API token (via `Navigator.pop`).
///
/// How it works: the server's login page is shown in a WebView and the
/// provider's form is submitted. After the identity provider redirects back
/// to the server, a small script – running on the server's own origin –
/// reads the existing token from `GET /api/profile/` (or creates one if the
/// user has none yet) and hands it to the app. The app never sees the SSO
/// password. Cookies and web storage are wiped afterwards.
class SsoLoginPage extends StatefulWidget {
  const SsoLoginPage({super.key, required this.baseUrl, required this.provider, this.tls = TlsConfig.none});

  final String baseUrl;
  final SsoProvider provider;

  /// Certificates explicitly trusted by the user are accepted here as well.
  /// (Client certificates need the native sign-in, see `SsoActivity.kt`.)
  final TlsConfig tls;

  @override
  State<SsoLoginPage> createState() => _SsoLoginPageState();
}

class _SsoLoginPageState extends State<SsoLoginPage> {
  late final WebViewController _controller;
  late final Uri _base = Uri.parse(widget.baseUrl);
  double _progress = 0;
  bool _submitted = false;
  bool _fetching = false;
  bool _done = false;
  String? _error;
  String _host = '';

  @override
  void initState() {
    super.initState();
    _host = _base.host;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('NgxSso', onMessageReceived: (m) => _onMessage(m.message))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => mounted ? setState(() => _progress = p / 100) : null,
          onUrlChange: (change) {
            final uri = Uri.tryParse(change.url ?? '');
            if (uri != null && mounted) setState(() => _host = uri.host);
          },
          onPageFinished: _onPageFinished,
          onSslAuthError: (error) {
            final der = error.certificate?.data;
            if (der != null && widget.tls.trusts(sha256Fingerprint(der))) {
              unawaited(error.proceed());
            } else {
              AppLogger.warning('SSO', 'Untrusted certificate');
              unawaited(error.cancel());
              if (mounted && !_done) setState(() => _error = 'certificate');
            }
          },
          onWebResourceError: (e) {
            if (e.isForMainFrame ?? false) {
              AppLogger.warning('SSO', 'Page load failed (${e.errorCode})');
              if (mounted && !_done) setState(() => _error = 'load_${e.errorCode}');
            }
          },
        ),
      );
    unawaited(_start());
  }

  Future<void> _start() async {
    await _wipe();
    await _controller.loadRequest(Uri.parse('${widget.baseUrl}/accounts/login/'));
  }

  Future<void> _wipe() async {
    try {
      await WebViewCookieManager().clearCookies();
      await _controller.clearLocalStorage();
      await _controller.clearCache();
    } catch (e) {
      AppLogger.warning('SSO', 'Could not clear web data', e);
    }
  }

  bool _sameOrigin(Uri uri) => uri.host == _base.host && uri.port == _base.port && uri.scheme == _base.scheme;

  String get _rootPath => _base.path.endsWith('/') ? _base.path.substring(0, _base.path.length - 1) : _base.path;

  Future<void> _onPageFinished(String url) async {
    if (_done || _error != null) return;
    final uri = Uri.tryParse(url);
    if (uri == null || !_sameOrigin(uri)) return;
    final path = uri.path.substring(_rootPath.length.clamp(0, uri.path.length));
    if (path.startsWith('/accounts/login') && !_submitted) {
      _submitted = true;
      final selector = 'form[action*="${widget.provider.loginPath}"]';
      await _controller.runJavaScript(
        'var f=document.querySelector(${jsonEncode(selector)});'
        'if(f){f.submit();}else{NgxSso.postMessage(JSON.stringify({error:"provider_form_missing"}));}',
      );
    } else if (!path.startsWith('/accounts/') && !_fetching) {
      // Back on the server outside the login flow: signed in.
      _fetching = true;
      await _controller.runJavaScript(_tokenScript());
    }
  }

  String _tokenScript() {
    final profile = jsonEncode('${widget.baseUrl}/api/profile/');
    final generate = jsonEncode('${widget.baseUrl}/api/profile/generate_auth_token/');
    return '''
(async function () {
  const send = (o) => NgxSso.postMessage(JSON.stringify(o));
  try {
    const headers = {'Accept': 'application/json'};
    let r = await fetch($profile, {credentials: 'same-origin', headers});
    if (!r.ok) { send({error: 'profile_' + r.status}); return; }
    let p = await r.json();
    let t = p.auth_token;
    if (!t) {
      const c = (document.cookie.match(/(?:^|; )csrftoken=([^;]+)/) || [])[1] || '';
      r = await fetch($generate, {method: 'POST', credentials: 'same-origin',
        headers: Object.assign({'X-CSRFToken': c}, headers)});
      if (r.ok) { p = await r.json(); t = (typeof p === 'string') ? p : (p.token || p.auth_token); }
    }
    send(t ? {token: t} : {error: 'no_token'});
  } catch (e) { send({error: 'script'}); }
})();
''';
  }

  Future<void> _onMessage(String message) async {
    if (_done) return;
    final result = parseSsoMessage(message);
    if (result.token != null) {
      _done = true;
      await _wipe();
      if (mounted) Navigator.of(context).pop(result.token);
    } else {
      AppLogger.warning('SSO', 'Token not obtained: ${result.error}');
      if (mounted) setState(() => _error = result.error);
    }
  }

  @override
  void dispose() {
    if (!_done) unawaited(_wipe());
    super.dispose();
  }

  Future<void> _retry() async {
    setState(() {
      _error = null;
      _submitted = false;
      _fetching = false;
      _progress = 0;
    });
    await _start();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final secure = _base.scheme == 'https';
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.cancel,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Icon(
              secure ? Icons.lock_outline : Icons.lock_open,
              size: 16,
              color: secure ? scheme.primary : scheme.error,
            ),
            const SizedBox(width: Insets.sm),
            Expanded(child: Text(_host, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
        bottom: _progress > 0 && _progress < 1 && _error == null
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(value: _progress, minHeight: 2),
              )
            : null,
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(Insets.xxl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, size: 40, color: scheme.error),
                    const SizedBox(height: Insets.lg),
                    Text(l.ssoFailed(_error!), textAlign: TextAlign.center),
                    const SizedBox(height: Insets.xl),
                    FilledButton(onPressed: _retry, child: Text(l.retry)),
                  ],
                ),
              ),
            )
          : WebViewWidget(controller: _controller),
    );
  }
}
