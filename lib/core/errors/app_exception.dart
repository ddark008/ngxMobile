import 'dart:io';

import 'package:dio/dio.dart';

/// Categories of failures the UI knows how to explain to the user.
enum AppErrorKind {
  /// No network or the server could not be reached.
  network,

  /// The request took too long.
  timeout,

  /// The token is invalid or expired (HTTP 401).
  unauthorized,

  /// The user lacks permissions for the action (HTTP 403).
  forbidden,

  /// The resource does not exist (HTTP 404).
  notFound,

  /// The server rejected the input (HTTP 400).
  validation,

  /// The server version or API version is not supported.
  unsupportedServer,

  /// The server certificate is not trusted (self-signed, unknown CA,
  /// expired, wrong host name).
  certificate,

  /// The server requires a client certificate (mutual TLS) or rejected the
  /// configured one, or the certificate file cannot be read.
  clientCertificate,

  /// The configured CA certificate cannot be read.
  caCertificate,

  /// 5xx and unexpected server responses.
  server,

  /// Local storage, file system or other client side problems.
  local,

  /// The operation was cancelled by the user.
  cancelled,

  unknown,
}

/// A failure with a stable [kind] for UI mapping and a technical [message]
/// that is safe to log (it never contains tokens or document contents).
class AppException implements Exception {
  const AppException(this.kind, {this.message, this.statusCode, this.details});

  final AppErrorKind kind;
  final String? message;
  final int? statusCode;

  /// Field errors returned by the Paperless-ngx API (HTTP 400), if any.
  final Map<String, List<String>>? details;

  bool get isConnectivityProblem => kind == AppErrorKind.network || kind == AppErrorKind.timeout;

  /// Converts any thrown object into an [AppException].
  static AppException from(Object error) {
    if (error is AppException) return error;
    if (error is DioException) return _fromDio(error);
    if (error is SocketException || error is HttpException) {
      return AppException(AppErrorKind.network, message: '$error');
    }
    if (error is TlsException) return _fromTls(error);
    if (error is FileSystemException) {
      return AppException(AppErrorKind.local, message: error.message);
    }
    return AppException(AppErrorKind.unknown, message: error.runtimeType.toString());
  }

  static AppException _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const AppException(AppErrorKind.timeout);
      case DioExceptionType.cancel:
        return const AppException(AppErrorKind.cancelled);
      case DioExceptionType.badCertificate:
        return const AppException(AppErrorKind.certificate);
      case DioExceptionType.connectionError:
        final inner = e.error;
        if (inner is TlsException) return _fromTls(inner);
        if (inner is AppException) return inner;
        if (inner is SocketException && _looksLikeClientCertRejection('$inner')) {
          return AppException(AppErrorKind.clientCertificate, message: '$inner');
        }
        return AppException(AppErrorKind.network, message: e.message);
      case DioExceptionType.badResponse:
        return _fromStatus(e.response);
      case DioExceptionType.unknown:
        final inner = e.error;
        // Dropped connections (proxy/VPN restarts, server shutting down)
        // surface as HttpException("Connection closed ...").
        if (inner is SocketException || inner is HttpException) {
          return AppException(AppErrorKind.network, message: '$inner');
        }
        if (inner is TlsException) return _fromTls(inner);
        if (inner is AppException) return inner;
        return AppException(AppErrorKind.unknown, message: e.message);
    }
  }

  /// Handshake failures caused by the *client* certificate (missing or
  /// rejected) versus an untrusted *server* certificate.
  static AppException _fromTls(TlsException e) {
    final text = '$e';
    if (_looksLikeClientCertRejection(text)) return AppException(AppErrorKind.clientCertificate, message: text);
    // The connection broke off during the handshake (server down, proxy or
    // VPN gone): a connectivity problem, not an untrusted certificate.
    final t = text.toUpperCase();
    if (t.contains('CONNECTION TERMINATED DURING HANDSHAKE') ||
        t.contains('CONNECTION RESET') ||
        t.contains('CONNECTION CLOSED') ||
        t.contains('UNEXPECTED_EOF') ||
        t.contains('BROKEN PIPE')) {
      return AppException(AppErrorKind.network, message: text);
    }
    return AppException(AppErrorKind.certificate, message: text);
  }

  static bool _looksLikeClientCertRejection(String text) {
    final t = text.toUpperCase();
    return t.contains('CERTIFICATE_REQUIRED') ||
        t.contains('ALERT_BAD_CERTIFICATE') ||
        t.contains('ALERT_CERTIFICATE_UNKNOWN') ||
        t.contains('ALERT_UNKNOWN_CA') ||
        t.contains('ALERT_HANDSHAKE_FAILURE') ||
        t.contains('ALERT_ACCESS_DENIED') ||
        t.contains('UNSUPPORTED_CERTIFICATE') ||
        t.contains('CERTIFICATE_REVOKED') ||
        t.contains('CERTIFICATE_EXPIRED');
  }

  static AppException _fromStatus(Response<dynamic>? response) {
    final code = response?.statusCode;
    // Reverse proxies (nginx `ssl_verify_client`, Traefik, Caddy) answer
    // with 400/403/495/496 and an HTML page when no or a bad client
    // certificate was sent over TLS 1.3.
    final raw = response?.data;
    if (code == 495 || code == 496) return AppException(AppErrorKind.clientCertificate, statusCode: code);
    if ((code == 400 || code == 403) &&
        raw is String &&
        RegExp('SSL certificate', caseSensitive: false).hasMatch(raw)) {
      return AppException(AppErrorKind.clientCertificate, statusCode: code);
    }
    final details = _parseDetails(response?.data);
    final detailText = details?.values.expand((v) => v).join(' ');
    return switch (code) {
      400 => AppException(AppErrorKind.validation, statusCode: code, details: details, message: detailText),
      401 => AppException(AppErrorKind.unauthorized, statusCode: code),
      403 => AppException(AppErrorKind.forbidden, statusCode: code, message: detailText),
      404 => AppException(AppErrorKind.notFound, statusCode: code),
      406 => AppException(AppErrorKind.unsupportedServer, statusCode: code),
      _ => AppException(AppErrorKind.server, statusCode: code, message: detailText),
    };
  }

  static Map<String, List<String>>? _parseDetails(Object? data) {
    if (data is! Map) return null;
    final result = <String, List<String>>{};
    for (final entry in data.entries) {
      final value = entry.value;
      if (value is List) {
        result['${entry.key}'] = value.map((e) => '$e').toList();
      } else if (value is String) {
        result['${entry.key}'] = [value];
      }
    }
    return result.isEmpty ? null : result;
  }

  @override
  String toString() =>
      'AppException(${kind.name}${statusCode != null ? ', $statusCode' : ''}'
      '${message != null ? ', $message' : ''})';
}
