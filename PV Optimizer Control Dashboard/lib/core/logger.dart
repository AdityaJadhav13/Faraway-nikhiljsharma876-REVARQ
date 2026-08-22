import 'package:flutter/foundation.dart';

/// Structured, levelled logger for Solar Intelligence.
///
/// Usage:
///   AppLogger.info('Provider', 'Polling started');
///   AppLogger.error('HardwareService', 'Timeout', error: e, stack: st);
///
/// Logs are always written via [debugPrint] (no-op in release builds).
/// Extend with a crash-reporting service (Sentry, Crashlytics) by calling
/// [AppLogger.addSink] — no caller changes needed.
abstract class AppLogger {
  AppLogger._();

  static final List<void Function(LogLevel, String)> _sinks = [];

  /// Register an extra log sink (e.g. Crashlytics in production).
  static void addSink(void Function(LogLevel level, String message) sink) {
    _sinks.add(sink);
  }

  static void info(String tag, String msg) =>
      _log(LogLevel.info, tag, msg);

  static void warning(String tag, String msg, {Object? error}) =>
      _log(LogLevel.warning, tag, error != null ? '$msg — $error' : msg);

  static void error(
    String tag,
    String msg, {
    Object? error,
    StackTrace? stack,
  }) {
    _log(LogLevel.error, tag, error != null ? '$msg — $error' : msg);
    if (stack != null) debugPrint('[ERROR STACK] $stack');
  }

  static void _log(LogLevel level, String tag, String msg) {
    final now = DateTime.now();
    final ts = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
    final line = '[$ts][${level.name.toUpperCase()}][$tag] $msg';
    debugPrint(line);
    for (final sink in _sinks) {
      sink(level, line);
    }
  }
}

enum LogLevel { info, warning, error }
