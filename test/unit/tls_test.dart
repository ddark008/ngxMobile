import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngx_mobile/core/errors/app_exception.dart';
import 'package:ngx_mobile/data/api/paperless_api.dart';
import 'package:ngx_mobile/data/api/tls.dart';
import 'package:ngx_mobile/domain/models/tls_config.dart';

const _dir = 'test/helpers/tls';
Uint8List _bytes(String name) => File('$_dir/$name').readAsBytesSync();

/// A minimal Paperless-ngx endpoint behind TLS that requires a client
/// certificate signed by the test CA – answering like nginx with
/// `ssl_verify_client on` when none is sent.
Future<HttpServer> _startServer() async {
  final context = SecurityContext()
    ..useCertificateChain('$_dir/server.pem')
    ..usePrivateKey('$_dir/server.key')
    ..setTrustedCertificates('$_dir/ca.pem');
  final server = await HttpServer.bindSecure(InternetAddress.loopbackIPv4, 0, context, requestClientCertificate: true);
  server.listen((request) async {
    if (request.certificate == null) {
      request.response
        ..statusCode = 400
        ..headers.contentType = ContentType.html
        ..write('<html><center>No required SSL certificate was sent</center></html>');
      await request.response.close();
      return;
    }
    final ok = request.headers.value(HttpHeaders.authorizationHeader) == 'Token secret-token-1234567890';
    request.response
      ..statusCode = ok ? 200 : 401
      ..headers.contentType = ContentType.json
      ..headers.set('X-Api-Version', '9')
      ..headers.set('X-Version', '2.20.0')
      ..write(
        jsonEncode(
          ok
              ? {
                  'user': {'id': 1, 'username': 'mtls'},
                }
              : {'detail': 'Invalid token.'},
        ),
      );
    await request.response.close();
  });
  return server;
}

void main() {
  group('TlsConfig', () {
    test('round-trips through JSON', () {
      final tls = TlsConfig(
        clientCertificate: Uint8List.fromList([1, 2, 3]),
        clientCertificatePassword: 'pw',
        clientCertificateName: 'me.p12',
        caCertificate: Uint8List.fromList([4, 5]),
        caCertificateName: 'ca.pem',
        trustedFingerprints: const ['AA:BB'],
      );
      final decoded = TlsConfig.tryDecode(tls.encode());
      expect(decoded, tls);
      expect(TlsConfig.tryDecode('not json'), isNull);
      expect(TlsConfig.none.isEmpty, isTrue);
      expect(tls.withoutClientCertificate().hasClientCertificate, isFalse);
      expect(tls.withoutCaCertificate().hasCaCertificate, isFalse);
    });

    test('fingerprints are normalised', () {
      expect(normalizeFingerprint('ab cd:ef'), 'AB:CD:EF');
      const tls = TlsConfig();
      final trusted = tls.withTrusted('aabb');
      expect(trusted.trusts('AA:BB'), isTrue);
      expect(trusted.withTrusted('AA:BB').trustedFingerprints, hasLength(1));
    });

    test('DER certificates are converted to PEM', () {
      final pem = ascii.decode(ensurePem(_bytes('ca.der')));
      expect(pem, startsWith('-----BEGIN CERTIFICATE-----'));
      expect(ensurePem(_bytes('ca.pem')), _bytes('ca.pem'));
    });

    test('client certificate validation', () {
      expect(validateClientCertificate(_bytes('client.p12'), 'test-secret'), isNull);
      expect(validateClientCertificate(_bytes('client_bundle.pem'), null), isNull);
      expect(validateClientCertificate(_bytes('client.p12'), 'wrong')?.kind, AppErrorKind.clientCertificate);
      expect(validateCaCertificate(_bytes('ca.der')), isNull);
      expect(validateCaCertificate(Uint8List.fromList(utf8.encode('garbage')))?.kind, AppErrorKind.caCertificate);
    });
  });

  group('error mapping', () {
    test('client certificate rejections', () {
      expect(
        AppException.from(const HandshakeException('TLSV13_ALERT_CERTIFICATE_REQUIRED')).kind,
        AppErrorKind.clientCertificate,
      );
      expect(
        AppException.from(const HandshakeException('CERTIFICATE_VERIFY_FAILED: self signed certificate')).kind,
        AppErrorKind.certificate,
      );
      expect(
        AppException.from(const HandshakeException('Connection terminated during handshake')).kind,
        AppErrorKind.network,
        reason: 'a server that is down is a connectivity problem',
      );
      Response<String> response(int code, String body) =>
          Response(requestOptions: RequestOptions(), statusCode: code, data: body);
      DioException bad(int code, String body) =>
          DioException.badResponse(statusCode: code, requestOptions: RequestOptions(), response: response(code, body));
      expect(
        AppException.from(bad(400, '<html>400 No required SSL certificate was sent</html>')).kind,
        AppErrorKind.clientCertificate,
      );
      expect(AppException.from(bad(496, '')).kind, AppErrorKind.clientCertificate);
      expect(AppException.from(bad(400, '{"title": ["required"]}')).kind, AppErrorKind.validation);
    });
  });

  group('mutual TLS against a real TLS server', () {
    late HttpServer server;
    late String url;
    const token = 'secret-token-1234567890';

    setUp(() async {
      server = await _startServer();
      url = 'https://127.0.0.1:${server.port}';
    });
    tearDown(() => server.close(force: true));

    test('unknown CA: fails, captures the certificate, works once trusted', () async {
      final capture = CertificateCapture();
      final error = await PaperlessApi.probe(
        url,
        token: token,
        capture: capture,
      ).then<Object?>((_) => null, onError: (Object e) => e);
      expect(AppException.from(error!).kind, AppErrorKind.certificate);
      final cert = capture.last;
      expect(cert, isNotNull);
      expect(cert!.host, '127.0.0.1');
      expect(cert.fingerprint, matches(RegExp(r'^([0-9A-F]{2}:){31}[0-9A-F]{2}$')));

      // Trusted, but still no client certificate → rejected by the server.
      final trusted = TlsConfig(trustedFingerprints: [cert.fingerprint]);
      final noClient = await PaperlessApi.probe(
        url,
        token: token,
        tls: trusted,
      ).then<Object?>((_) => null, onError: (Object e) => e);
      expect(AppException.from(noClient!).kind, AppErrorKind.clientCertificate);

      final withClient = trusted.copyWith(
        clientCertificate: _bytes('client.p12'),
        clientCertificatePassword: 'test-secret',
      );
      final info = await PaperlessApi.probe(url, token: token, tls: withClient);
      expect(info.username, 'mtls');
      expect(info.apiVersion, 9);
    });

    test('own CA and PEM client certificate', () async {
      final tls = TlsConfig(caCertificate: _bytes('ca.der'), clientCertificate: _bytes('client_bundle.pem'));
      final info = await PaperlessApi.probe(url, token: token, tls: tls);
      expect(info.serverVersion, '2.20.0');

      final api = PaperlessApi(baseUrl: url, token: token, apiVersion: 9, tls: tls);
      addTearDown(api.close);
      final response = await api.dio.get<Object?>('ui_settings/');
      expect(response.statusCode, 200);
    });

    test('wrong certificate password is reported as client certificate problem', () async {
      final tls = TlsConfig(
        caCertificate: _bytes('ca.pem'),
        clientCertificate: _bytes('client.p12'),
        clientCertificatePassword: 'wrong',
      );
      final error = await PaperlessApi.probe(
        url,
        token: token,
        tls: tls,
      ).then<Object?>((_) => null, onError: (Object e) => e);
      expect(AppException.from(error!).kind, AppErrorKind.clientCertificate);
    });
  });

  group('native tunnel protocol (KeyChain certificates)', () {
    late HttpServer server;
    late ServerSocket tunnel;
    late String url;
    const token = 'secret-token-1234567890';
    const secret = 'tunnel-secret';
    final requests = <Map<String, Object?>>[];

    /// Mimics TlsTunnel.kt: reads the JSON line, does TLS with the client
    /// certificate, checks pins, answers OK / CERT / ERR and pipes.
    Future<ServerSocket> startFakeTunnel() async {
      final s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      s.listen((client) async {
        final buffer = <int>[];
        // Lives as long as the test connection.
        // ignore: cancel_subscriptions
        late StreamSubscription<Uint8List> sub;
        SecureSocket? upstream;
        var connected = false;
        sub = client.listen((data) async {
          if (connected) {
            upstream!.add(data);
            return;
          }
          buffer.addAll(data);
          final nl = buffer.indexOf(10);
          if (nl < 0) return;
          sub.pause();
          final req = jsonDecode(utf8.decode(buffer.sublist(0, nl))) as Map<String, Object?>;
          requests.add(req);
          if (req['secret'] != secret) {
            await client.close();
            return;
          }
          X509Certificate? seen;
          final context = SecurityContext(withTrustedRoots: false)
            ..useCertificateChainBytes(_bytes('client.p12'), password: 'test-secret')
            ..usePrivateKeyBytes(_bytes('client.p12'), password: 'test-secret');
          upstream = await SecureSocket.connect(
            req['host']! as String,
            req['port']! as int,
            context: context,
            onBadCertificate: (cert) {
              seen = cert;
              return true; // decided below, like the Kotlin tunnel
            },
          );
          final fp = sha256Fingerprint(seen?.der ?? upstream!.peerCertificate!.der);
          if (!(req['fingerprints']! as List).contains(fp)) {
            client.add(
              utf8.encode(
                'CERT ${jsonEncode({'host': req['host'], 'fingerprint': fp, 'subject': seen?.subject, 'issuer': seen?.issuer})}\n',
              ),
            );
            await client.close();
            upstream!.destroy();
            return;
          }
          client.add(utf8.encode('OK\n'));
          connected = true;
          if (nl + 1 < buffer.length) upstream!.add(buffer.sublist(nl + 1));
          upstream!.listen(client.add, onDone: client.close);
          sub.resume();
        });
      });
      return s;
    }

    setUp(() async {
      requests.clear();
      server = await _startServer();
      tunnel = await startFakeTunnel();
      url = 'https://127.0.0.1:${server.port}';
    });
    tearDown(() async {
      await server.close(force: true);
      await tunnel.close();
    });

    test('untrusted certificate is reported, then the pinned one works through the tunnel', () async {
      final info = (port: tunnel.port, secret: secret);
      var tls = const TlsConfig(keyChainAlias: 'my-cert');
      final capture = CertificateCapture();
      final client = HttpClient()
        ..connectionFactory = (uri, _, _) => connectThroughTunnel(uri, tls, capture: capture, info: info);
      final error = await client
          .getUrl(Uri.parse('$url/api/ui_settings/'))
          .then((r) => r.close())
          .then<Object?>((_) => null, onError: (Object e) => e);
      expect(AppException.from(error!).kind, AppErrorKind.certificate);
      expect(capture.last?.fingerprint, isNotEmpty);
      expect(requests.single['alias'], 'my-cert');

      tls = tls.withTrusted(capture.last!.fingerprint);
      final client2 = HttpClient()..connectionFactory = (uri, _, _) => connectThroughTunnel(uri, tls, info: info);
      final request = await client2.getUrl(Uri.parse('$url/api/ui_settings/'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Token $token');
      final response = await request.close();
      expect(response.statusCode, 200, reason: 'the tunnel presented the client certificate');
      expect(await utf8.decodeStream(response), contains('mtls'));
      client2.close(force: true);
      client.close(force: true);
    });

    test('a missing tunnel is reported as client certificate problem', () async {
      TlsTunnelInfo.supportDir = Directory.systemTemp.createTempSync('no_tunnel');
      expect(TlsTunnelInfo.read(), isNull);
      expect(
        () => connectThroughTunnel(Uri.parse(url), const TlsConfig(keyChainAlias: 'x')),
        throwsA(isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.clientCertificate)),
      );
    });
  });

  test('system CAs can be switched off', () async {
    final server = await _startServer();
    addTearDown(() => server.close(force: true));
    final url = 'https://127.0.0.1:${server.port}';
    // Own CA without system roots still works …
    final info = await PaperlessApi.probe(
      url,
      token: 'secret-token-1234567890',
      tls: TlsConfig(
        caCertificate: _bytes('ca.pem'),
        clientCertificate: _bytes('client_bundle.pem'),
        trustSystemCertificates: false,
      ),
    );
    expect(info.username, 'mtls');
    expect(const TlsConfig(trustSystemCertificates: false).isEmpty, isFalse);
    expect(
      TlsConfig.tryDecode(const TlsConfig(trustSystemCertificates: false, keyChainAlias: 'a').encode()),
      const TlsConfig(trustSystemCertificates: false, keyChainAlias: 'a'),
    );
  });
}
