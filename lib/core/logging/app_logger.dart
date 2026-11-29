import 'dart:collection';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class LogRecord {
  LogRecord(this.level, this.tag, this.message, this.time);

  final LogLevel level;
  final String tag;
  final String message;
  final DateTime time;

  @override
  String toString() => '${time.toIso8601String()} ${level.name.toUpperCase().padRight(7)} [$tag] $message';
}

/// Central logger.
///
/// * Every message passes through [redact] so tokens, passwords and
///   authorization headers never end up in logs.
/// * Records are kept in a small in-memory ring buffer which the user can
///   inspect and share from the diagnostics screen. Nothing is written to disk
///   and nothing is sent anywhere automatically.
abstract final class AppLogger {
  static const int _capacity = 400;
  static final ListQueue<LogRecord> _buffer = ListQueue<LogRecord>(_capacity);

  static LogLevel minimumLevel = kReleaseMode ? LogLevel.info : LogLevel.debug;

  static final RegExp _authHeader = RegExp(
    r'(Authorization\s*[:=]\s*)(Token|Bearer|Basic)\s+\S+',
    caseSensitive: false,
  );
  static final RegExp _secretValue = RegExp(
    r'((?:token|password|passwd|secret|api[_-]?key)["\x27]?\s*[:=]\s*["\x27]?)[^\s"\x27&,}]+',
    caseSensitive: false,
  );

  static List<LogRecord> get records => List.unmodifiable(_buffer);

  static String redact(String input) => input
      .replaceAllMapped(_authHeader, (m) => '${m[1]}${m[2]} <redacted>')
      .replaceAllMapped(_secretValue, (m) => '${m[1]}<redacted>');

  static void debug(String tag, String message, [Object? error]) =>
      _log(LogLevel.debug, tag, error == null ? message : '$message: $error');
  static void info(String tag, String message, [Object? error]) =>
      _log(LogLevel.info, tag, error == null ? message : '$message: $error');
  static void warning(String tag, String message, [Object? error]) =>
      _log(LogLevel.warning, tag, error == null ? message : '$message: $error');
  static void error(String tag, String message, [Object? error, StackTrace? stack]) {
    _log(LogLevel.error, tag, error == null ? message : '$message: $error');
    if (stack != null && !kReleaseMode) {
      developer.log(stack.toString(), name: tag, level: 1000);
    }
  }

  static void clear() => _buffer.clear();

  static void _log(LogLevel level, String tag, String message) {
    if (level.index < minimumLevel.index) return;
    final record = LogRecord(level, tag, redact(message), DateTime.now());
    if (_buffer.length >= _capacity) _buffer.removeFirst();
    _buffer.addLast(record);
    developer.log(record.message, name: tag, level: 500 + level.index * 200);
  }
}
