import 'package:dio/dio.dart';

import '../../core/logging/app_logger.dart';
import '../../domain/models/sso.dart';
import '../../domain/models/tls_config.dart';
import 'paperless_api.dart';
import 'tls.dart';

final RegExp _formPattern = RegExp(
  r'<form\b[^>]*\baction="(?<action>[^"]*/accounts/(?<type>[a-z0-9_\-]+)/(?<id>[A-Za-z0-9_\-.]+)/login/[^"]*)"[^>]*>(?<body>.*?)</form>',
  caseSensitive: false,
  dotAll: true,
);
final RegExp _buttonPattern = RegExp(r'<button\b[^>]*>(?<label>.*?)</button>', caseSensitive: false, dotAll: true);
final RegExp _passwordField = RegExp(r'name="password"', caseSensitive: false);

String _plainText(String html) => html
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#x27;', "'")
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Extracts SSO providers from the HTML of Paperless-ngx' `/accounts/login/`
/// page. Each provider is rendered by django-allauth as a form that POSTs to
/// `/accounts/<type>/<id>/login/`.
LoginOptions parseLoginPage(String html) {
  final providers = <SsoProvider>[];
  for (final m in _formPattern.allMatches(html)) {
    final id = m.namedGroup('id')!;
    final type = m.namedGroup('type')!;
    final label = _buttonPattern.firstMatch(m.namedGroup('body')!)?.namedGroup('label');
    final name = label == null || _plainText(label).isEmpty ? id : _plainText(label);
    final provider = SsoProvider(type: type, id: id, name: name);
    if (!providers.contains(provider)) providers.add(provider);
  }
  // The classic form posts to /accounts/login/ and contains a password field.
  return LoginOptions(
    ssoProviders: providers,
    passwordLoginEnabled: _passwordField.hasMatch(html) || providers.isEmpty,
  );
}

/// Asks the server which login methods it offers. Never throws: any problem
/// (old server, network error, unexpected page) simply means "no SSO", so
/// the regular login keeps working.
Future<LoginOptions> discoverLoginOptions(String baseUrl, {HttpClientAdapter? adapter, TlsConfig? tls}) async {
  final root = normalizeServerUrl(baseUrl);
  final dio = Dio(
    BaseOptions(
      baseUrl: root,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 10),
      responseType: ResponseType.plain,
      followRedirects: true,
      maxRedirects: 4,
      headers: {'Accept': 'text/html', 'User-Agent': 'ngxMobile'},
      validateStatus: (code) => code != null && code < 400,
    ),
  );
  final effective = adapter ?? tlsAdapter(tls);
  if (effective != null) dio.httpClientAdapter = effective;
  try {
    final response = await dio.get<String>('/accounts/login/');
    final options = parseLoginPage(response.data ?? '');
    if (options.hasSso) return options;
    // PAPERLESS_REDIRECT_LOGIN_TO_SSO: the login page forwards straight to
    // the provider, so the final URL itself is the provider's login endpoint.
    final match = RegExp(r'/accounts/([a-z0-9_\-]+)/([A-Za-z0-9_\-.]+)/login/?$').firstMatch(response.realUri.path);
    if (match != null && match.group(1) != 'password') {
      return LoginOptions(
        ssoProviders: [SsoProvider(type: match.group(1)!, id: match.group(2)!, name: match.group(2)!)],
        passwordLoginEnabled: false,
      );
    }
    return options;
  } on DioException catch (e) {
    AppLogger.debug('SSO', 'Login page not available (${e.type.name})');
    return const LoginOptions();
  } catch (e) {
    AppLogger.debug('SSO', 'Login page not parsed', e);
    return const LoginOptions();
  } finally {
    dio.close();
  }
}

/// Parses the message the SSO WebView posts back after trying to read the API
/// token: `{"token": "…"}` or `{"error": "…"}`.
({String? token, String? error}) parseSsoMessage(String message) {
  final token = RegExp(r'"token"\s*:\s*"([^"]+)"').firstMatch(message)?.group(1);
  if (token != null && token.length >= 20) return (token: token, error: null);
  final error = RegExp(r'"error"\s*:\s*"([^"]*)"').firstMatch(message)?.group(1);
  return (token: null, error: error ?? 'no_token');
}
