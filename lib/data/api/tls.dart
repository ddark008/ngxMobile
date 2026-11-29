import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/models/tls_config.dart';

/// Remembers the server certificate that failed validation during the last
/// connection attempt, so the UI can offer to trust it.
class CertificateCapture {
  CertificateInfo? last;

  void clear() => last = null;
}

CertificateInfo describeCertificate(X509Certificate cert, String host) => CertificateInfo(
  host: host,
  fingerprint: sha256Fingerprint(cert.der),
  subject: cert.subject,
  issuer: cert.issuer,
  validFrom: cert.startValidity,
  validUntil: cert.endValidity,
);

/// Builds the [SecurityContext] for [tls]: system roots, the optional extra
/// CA and the optional client certificate.
///
/// Throws an [AppException] of kind [AppErrorKind.clientCertificate] when the
/// client certificate cannot be read (wrong password, unsupported format).
SecurityContext buildSecurityContext(TlsConfig tls) {
  final context = SecurityContext(withTrustedRoots: tls.trustSystemCertificates);
  if (tls.hasCaCertificate) {
    try {
      context.setTrustedCertificatesBytes(ensurePem(tls.caCertificate!));
    } on TlsException catch (e) {
      throw AppException(AppErrorKind.caCertificate, message: e.osError?.message ?? e.message);
    }
  }
  if (tls.hasClientCertificate) {
    final password = tls.clientCertificatePassword?.isEmpty ?? true ? null : tls.clientCertificatePassword;
    try {
      context
        ..useCertificateChainBytes(tls.clientCertificate!, password: password)
        ..usePrivateKeyBytes(tls.clientCertificate!, password: password);
    } on TlsException catch (e) {
      throw AppException(AppErrorKind.clientCertificate, message: e.osError?.message ?? e.message);
    }
  }
  return context;
}

/// Checks that a client certificate (PKCS#12 or PEM) can be loaded with the
/// given password. Returns `null` on success or the error.
AppException? validateClientCertificate(Uint8List bytes, String? password) {
  try {
    buildSecurityContext(TlsConfig(clientCertificate: bytes, clientCertificatePassword: password));
    return null;
  } on AppException catch (e) {
    return e;
  }
}

/// Checks that a CA certificate (PEM or DER) can be loaded.
AppException? validateCaCertificate(Uint8List bytes) {
  try {
    buildSecurityContext(TlsConfig(caCertificate: bytes));
    return null;
  } on AppException catch (e) {
    return e;
  }
}

/// An [HttpClient] honouring [tls]. Server certificates that fail the normal
/// validation are accepted only if the user explicitly trusted their SHA-256
/// fingerprint – validation is never switched off globally.
HttpClient createTlsHttpClient(TlsConfig tls, {CertificateCapture? capture}) {
  if (tls.usesKeyChain) {
    // The private key lives in Android's credential store: Android performs
    // the TLS handshake in the native tunnel, Dart speaks plain HTTP to it.
    return HttpClient()
      ..connectionFactory = (uri, proxyHost, proxyPort) => uri.isScheme('https')
          ? connectThroughTunnel(uri, tls, capture: capture)
          : Socket.startConnect(uri.host, uri.port);
  }
  final client = HttpClient(context: buildSecurityContext(tls));
  client.badCertificateCallback = (cert, host, port) {
    final info = describeCertificate(cert, host);
    if (tls.trusts(info.fingerprint)) return true;
    capture?.last = info;
    return false;
  };
  return client;
}

/// Dio adapter for [tls]. Returns `null` when nothing special is configured
/// and no capture is wanted, so Dio's default adapter is used.
HttpClientAdapter? tlsAdapter(TlsConfig? tls, {CertificateCapture? capture}) {
  if ((tls == null || tls.isEmpty) && capture == null) return null;
  final config = tls ?? TlsConfig.none;
  return IOHttpClientAdapter(createHttpClient: () => createTlsHttpClient(config, capture: capture));
}

// -----------------------------------------------------------------------------
// Native TLS tunnel (client certificates from the Android credential store)
// -----------------------------------------------------------------------------

/// Where the tunnel publishes its port and secret (`files/tls_tunnel.json`,
/// see `TlsTunnel.kt`). Set once per isolate (app, background, file picker).
abstract final class TlsTunnelInfo {
  static Directory? supportDir;

  static const fileName = 'tls_tunnel.json';

  static ({int port, String secret})? read() {
    final dir = supportDir;
    if (dir == null) return null;
    try {
      final json = jsonDecode(File('${dir.path}/$fileName').readAsStringSync());
      if (json is! Map) return null;
      final port = json['port'];
      final secret = json['secret'];
      return port is int && secret is String ? (port: port, secret: secret) : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }
}

/// Connects to [uri] through the native tunnel. The returned socket carries
/// plain HTTP; TLS (with the KeyChain client certificate) is done by Android.
///
/// The tunnel answers with one status line before data flows: `OK`,
/// `CERT {json}` (untrusted server certificate, recorded in [capture]) or
/// `ERR <code> <message>`.
Future<ConnectionTask<Socket>> connectThroughTunnel(
  Uri uri,
  TlsConfig tls, {
  CertificateCapture? capture,
  ({int port, String secret})? info,
}) async {
  final tunnel = info ?? TlsTunnelInfo.read();
  if (tunnel == null) {
    throw const AppException(AppErrorKind.clientCertificate, message: 'TLS tunnel not available');
  }
  final task = await Socket.startConnect(InternetAddress.loopbackIPv4, tunnel.port);
  final socket = task.socket.then((s) async {
    final request = {
      'secret': tunnel.secret,
      'host': uri.host,
      'port': uri.hasPort ? uri.port : 443,
      'alias': tls.keyChainAlias,
      'trustSystem': tls.trustSystemCertificates,
      'fingerprints': tls.trustedFingerprints,
      if (tls.hasCaCertificate) 'ca': base64Encode(ensurePem(tls.caCertificate!)),
    };
    s.add(utf8.encode('${jsonEncode(request)}\n'));
    await s.flush();
    final tunnelSocket = _TunnelSocket(s);
    final status = await tunnelSocket.statusLine.timeout(const Duration(seconds: 45));
    if (status == 'OK') return tunnelSocket as Socket;
    s.destroy();
    if (status.startsWith('CERT ')) {
      final json = jsonDecode(status.substring(5)) as Map<String, Object?>;
      capture?.last = CertificateInfo(
        host: json['host'] as String? ?? uri.host,
        fingerprint: json['fingerprint'] as String? ?? '',
        subject: json['subject'] as String?,
        issuer: json['issuer'] as String?,
        validFrom: DateTime.tryParse(json['validFrom'] as String? ?? ''),
        validUntil: DateTime.tryParse(json['validUntil'] as String? ?? ''),
      );
      throw const HandshakeException('CERTIFICATE_VERIFY_FAILED: untrusted server certificate (tunnel)');
    }
    if (status.startsWith('ERR KEYCHAIN')) {
      throw AppException(AppErrorKind.clientCertificate, message: status.substring(4));
    }
    throw HandshakeException(status.startsWith('ERR ') ? status.substring(4) : status);
  });
  return ConnectionTask.fromSocket(socket, task.cancel);
}

/// A socket whose first line (the tunnel status) is consumed before the
/// HTTP client sees the stream.
class _TunnelSocket extends Stream<Uint8List> implements Socket {
  _TunnelSocket(this._socket) {
    _subscription = _socket.listen(
      _onData,
      onError: (Object e, StackTrace st) {
        if (!_status.isCompleted) {
          _status.completeError(e, st);
        } else {
          _controller.addError(e, st);
        }
      },
      onDone: () {
        if (!_status.isCompleted) {
          _status.completeError(const SocketException('TLS tunnel closed the connection'));
        }
        _controller.close();
      },
    );
    _controller
      ..onPause = _subscription.pause
      ..onResume = _subscription.resume
      ..onCancel = _subscription.cancel;
  }

  final Socket _socket;
  // Cancelled through the controller's onCancel when the HTTP client is done.
  // ignore: cancel_subscriptions
  late final StreamSubscription<Uint8List> _subscription;
  final _controller = StreamController<Uint8List>();
  final _status = Completer<String>();
  final _line = BytesBuilder(copy: false);

  Future<String> get statusLine => _status.future;

  void _onData(Uint8List data) {
    if (_status.isCompleted) {
      _controller.add(data);
      return;
    }
    final newline = data.indexOf(10);
    if (newline < 0) {
      _line.add(data);
      return;
    }
    _line.add(data.sublist(0, newline));
    _status.complete(utf8.decode(_line.takeBytes()).trim());
    if (newline + 1 < data.length) _controller.add(data.sublist(newline + 1));
  }

  @override
  StreamSubscription<Uint8List> listen(
    void Function(Uint8List event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => _controller.stream.listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);

  @override
  Encoding get encoding => _socket.encoding;

  @override
  set encoding(Encoding value) => _socket.encoding = value;

  @override
  void add(List<int> data) => _socket.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) => _socket.addError(error, stackTrace);

  @override
  Future<void> addStream(Stream<List<int>> stream) => _socket.addStream(stream);

  @override
  InternetAddress get address => _socket.address;

  @override
  Future<void> close() => _socket.close();

  @override
  void destroy() => _socket.destroy();

  @override
  Future<void> get done => _socket.done;

  @override
  Future<void> flush() => _socket.flush();

  @override
  Uint8List getRawOption(RawSocketOption option) => _socket.getRawOption(option);

  @override
  int get port => _socket.port;

  @override
  InternetAddress get remoteAddress => _socket.remoteAddress;

  @override
  int get remotePort => _socket.remotePort;

  @override
  bool setOption(SocketOption option, bool enabled) => _socket.setOption(option, enabled);

  @override
  void setRawOption(RawSocketOption option) => _socket.setRawOption(option);

  @override
  void write(Object? object) => _socket.write(object);

  @override
  void writeAll(Iterable<Object?> objects, [String separator = '']) => _socket.writeAll(objects, separator);

  @override
  void writeCharCode(int charCode) => _socket.writeCharCode(charCode);

  @override
  void writeln([Object? object = '']) => _socket.writeln(object);
}
