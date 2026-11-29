import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/data/api/sso_discovery.dart';
import 'package:ngx_mobile/domain/models/sso.dart';

import '../helpers/mock_paperless.dart';

String socialForm(String type, String id, String label) =>
    '<form method="POST" action="/accounts/$type/$id/login/?process="><input type="hidden" name="csrfmiddlewaretoken" value="x">'
    '<button type="submit" class="btn">$label</button></form>';

void main() {
  group('parseLoginPage', () {
    test('reads the provider from a real Paperless-ngx 3.5 login page (OIDC enabled)', () {
      final html = File('test/helpers/paperless_login_oidc.html').readAsStringSync();
      final options = parseLoginPage(html);
      expect(options.ssoProviders, [const SsoProvider(type: 'oidc', id: 'dex', name: 'Dex SSO')]);
      expect(options.ssoProviders.single.loginPath, '/accounts/oidc/dex/login/');
      expect(options.passwordLoginEnabled, isTrue);
    });

    test('a plain login page offers no SSO', () {
      final options = parseLoginPage('<form method="post" action="/accounts/login/"><input name="password"></form>');
      expect(options.hasSso, isFalse);
      expect(options.passwordLoginEnabled, isTrue);
    });

    test('several providers, escaped labels and duplicates', () {
      final options = parseLoginPage(
        '${socialForm('oidc', 'keycloak', 'Company &amp; Co SSO')}${socialForm('github', 'github', 'GitHub')}'
        '${socialForm('oidc', 'keycloak', 'Company &amp; Co SSO')}',
      );
      expect(options.ssoProviders.map((p) => '${p.type}/${p.id}:${p.name}'), [
        'oidc/keycloak:Company & Co SSO',
        'github/github:GitHub',
      ]);
    });

    test('SSO-only servers (regular login disabled) have no password field', () {
      final options = parseLoginPage(socialForm('oidc', 'sso', 'Sign in'));
      expect(options.hasSso, isTrue);
      expect(options.passwordLoginEnabled, isFalse);
    });

    test('falls back to the provider id when the button has no text', () {
      expect(parseLoginPage(socialForm('oidc', 'authentik', '  ')).ssoProviders.single.name, 'authentik');
    });
  });

  group('discoverLoginOptions', () {
    test('talks to the real server and returns its providers', () async {
      final mock = MockPaperless()..loginPageHtml = socialForm('oidc', 'dex', 'Dex SSO');
      final server = MockPaperlessServer(mock);
      await server.start();
      addTearDown(server.stop);
      final options = await discoverLoginOptions('${server.baseUrl}/');
      expect(options.ssoProviders.single.id, 'dex');
      expect(mock.requests.last.headers['authorization'], isNull, reason: 'discovery is unauthenticated');
    });

    test('never throws: unreachable server, error page, garbage', () async {
      final mock = MockPaperless()..offline = true;
      final server = MockPaperlessServer(mock);
      await server.start();
      addTearDown(server.stop);
      expect((await discoverLoginOptions(server.baseUrl)).hasSso, isFalse);
      expect((await discoverLoginOptions('http://127.0.0.1:1')).hasSso, isFalse);
      expect((await discoverLoginOptions('not a url')).hasSso, isFalse);
    });

    test('detects PAPERLESS_REDIRECT_LOGIN_TO_SSO (login page redirects to the provider)', () async {
      final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => http.close(force: true));
      http.listen((req) async {
        if (req.uri.path == '/accounts/login/') {
          req.response
            ..statusCode = 302
            ..headers.set('location', '/accounts/oidc/corp/login/');
        } else {
          req.response.write('<html>redirecting to the identity provider</html>');
        }
        await req.response.close();
      });
      final options = await discoverLoginOptions('http://127.0.0.1:${http.port}');
      expect(options.ssoProviders.single.id, 'corp');
      expect(options.passwordLoginEnabled, isFalse);
    });
  });

  group('parseSsoMessage', () {
    test('accepts a token', () {
      final token = 'a' * 40;
      expect(parseSsoMessage(jsonEncode({'token': token})).token, token);
    });
    test('rejects missing or implausible tokens', () {
      expect(parseSsoMessage('{"error":"profile_403"}'), (token: null, error: 'profile_403'));
      expect(parseSsoMessage('{"token":"short"}').token, isNull);
      expect(parseSsoMessage('garbage').error, 'no_token');
    });
  });
}
