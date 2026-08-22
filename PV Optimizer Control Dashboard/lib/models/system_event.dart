import 'package:flutter/foundation.dart';

/// Severity level of a system event.
enum EventSeverity { info, warning, fault, critical }

/// Immutable record of a single system event.
///
/// Events are produced exclusively by [SystemProvider] whenever meaningful
/// state transitions occur (mode change, fault detected, panel toggled, etc.).
/// Widgets only read this list — they never append to it.
@immutable
class SystemEvent {
  final String id; // unique, monotonically-increasing
  final DateTime timestamp;
  final EventSeverity severity;
  final String title;
  final String? detail; // optional extra context

  const SystemEvent({
    required this.id,
    required this.timestamp,
    required this.severity,
    required this.title,
    this.detail,
  });

  /// Convenience constructors by severity.
  factory SystemEvent.info(String title, {String? detail}) => SystemEvent(
    id: _nextId(),
    timestamp: DateTime.now(),
    severity: EventSeverity.info,
    title: title,
    detail: detail,
  );

  factory SystemEvent.warning(String title, {String? detail}) => SystemEvent(
    id: _nextId(),
    timestamp: DateTime.now(),
    severity: EventSeverity.warning,
    title: title,
    detail: detail,
  );

  factory SystemEvent.fault(String title, {String? detail}) => SystemEvent(
    id: _nextId(),
    timestamp: DateTime.now(),
    severity: EventSeverity.fault,
    title: title,
    detail: detail,
  );

  factory SystemEvent.critical(String title, {String? detail}) => SystemEvent(
    id: _nextId(),
    timestamp: DateTime.now(),
    severity: EventSeverity.critical,
    title: title,
    detail: detail,
  );

  static int _counter = 0;
  static String _nextId() => 'evt_${++_counter}';

  @override
  String toString() =>
      '[${severity.name.toUpperCase()}] ${timestamp.toIso8601String()} — $title';
}
