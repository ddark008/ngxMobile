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

  /// TLS/certificate problems.
  certificate,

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
    if (error is HandshakeException || error is TlsException) {
      return AppException(AppErrorKind.certificate, message: '$error');
    }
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
        if (inner is HandshakeException || inner is TlsException) {
          return AppException(AppErrorKind.certificate, message: '$inner');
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
        if (inner is HandshakeException || inner is TlsException) {
          return AppException(AppErrorKind.certificate, message: '$inner');
        }
        if (inner is AppException) return inner;
        return AppException(AppErrorKind.unknown, message: e.message);
    }
  }

  static AppException _fromStatus(Response<dynamic>? response) {
    final code = response?.statusCode;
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
