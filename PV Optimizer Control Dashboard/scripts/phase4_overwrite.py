#!/usr/bin/env python3
"""Phase 4 — overwrite system_provider.dart / alerts_card.dart / home_screen.dart cleanly."""
import os, textwrap

BASE = '/Users/adityajadhav/Downloads/solar_intelligence_flutter'

FILES = {}

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/providers/system_provider.dart'] = r"""
import 'dart:async';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/panel_model.dart';
import '../models/system_event.dart';
import '../models/system_model.dart';
import '../services/mock_service.dart';
import '../services/solar_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ControlException
// ─────────────────────────────────────────────────────────────────────────────

/// Thrown by provider command methods when an action is not permitted.
/// Catch in the UI to surface contextual messages without crashing the app.
class ControlException implements Exception {
  final String message;
  const ControlException(this.message);
  @override
  String toString() => 'ControlException: $message';
}

// ─────────────────────────────────────────────────────────────────────────────
// SystemProvider
// ─────────────────────────────────────────────────────────────────────────────

/// Single source of truth for all Solar Intelligence runtime state.
///
/// Design contract
/// ───────────────
/// • One immutable [SystemModel] snapshot — updated atomically via [_commit].
/// • [_commit] performs lightweight deep-equality before calling
///   [notifyListeners] → zero rebuild storms from floating-point telemetry.
/// • Polling debounce: a timer tick is silently dropped if the previous fetch
///   is still in flight → no overlapping calls, no race conditions.
/// • All command methods follow the pattern:
///     1. Guard   — throws [ControlException] on rejection (no mutation)
///     2. Optimistic commit — instant UI response
///     3. Async service call
///     4. Rollback + re-commit on service failure
/// • Energy accumulation (today / lifetime) lives here, never in widgets.
/// • Automatic disconnect detection after [AppConstants.disconnectTimeoutSeconds].
/// • Structured event log of the last [AppConstants.maxEventLogSize] entries.
///
/// Hardware swap: inject HttpHardwareService(baseUrl: AppConstants.apiBaseUrl)
/// in place of MockService — zero changes elsewhere in the codebase.
class SystemProvider extends ChangeNotifier {
  // ── Dependencies ──────────────────────────────────────────────────────────

  final SolarService _service;

  // ── Core state ────────────────────────────────────────────────────────────

  SystemModel _system = SystemModel.initial();

  // ── Polling bookkeeping ───────────────────────────────────────────────────

  Timer? _pollingTimer;

  /// True while a service fetch is in flight; ticks are dropped when set.
  bool _isFetching = false;

  /// Timestamp of last successful fetch — drives disconnect detection.
  DateTime? _lastSuccessfulFetch;

  // ── Energy accumulation bookkeeping ──────────────────────────────────────

  /// Calendar day of last poll — detects midnight day-rollover.
  int? _lastEnergyDay;

  // ── Event log ─────────────────────────────────────────────────────────────

  final List<SystemEvent> _events = [];

  // ── Last non-fatal error (surfaced to UI once, then cleared) ──────────────

  String? _lastError;

  // ── Constructor ───────────────────────────────────────────────────────────

  SystemProvider({SolarService? service})
      : _service = service ?? MockService() {
    _initialize();
  }

  // ── Public getters ────────────────────────────────────────────────────────

  /// Latest full system snapshot.
  SystemModel get system => _system;

  /// True when the last hardware fetch succeeded within the timeout window.
  bool get isConnected => _system.isConnected;

  /// True when mode is AUTO (MPPT-controlled, panel toggles locked).
  bool get isAutoMode => _system.mode == AppConstants.modeAuto;

  /// True when status is HEALTHY or OPTIMISING and device is reachable.
  bool get isHealthy =>
      isConnected &&
      (_system.status == AppConstants.systemHealthy ||
          _system.status == AppConstants.systemOptimizing);

  /// True when a fault condition is active.
  bool get isFault => _system.status == AppConstants.systemFault;

  /// Immutable snapshot of the event log, newest entry first.
  List<SystemEvent> get events => List.unmodifiable(_events);

  /// Most recent non-fatal error, or null.  Read by the UI; clear with [clearError].
  String? get lastError => _lastError;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  Future<void> _initialize() async {
    _log(SystemEvent.info('Provider initialising'));
    await _fetchOnce();
    _startPolling();
  }

  void _startPolling() {
    if (_pollingTimer?.isActive == true) return; // guard: no duplicate timers
    _pollingTimer = Timer.periodic(
      const Duration(seconds: AppConstants.refreshIntervalSeconds),
      (_) => _onPollTick(),
    );
    debugPrint('[SystemProvider] polling started '
        '(interval: ${AppConstants.refreshIntervalSeconds}s)');
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    debugPrint('[SystemProvider] polling stopped');
  }

  @override
  void dispose() {
    _stopPolling();
    super.dispose();
  }

  // ── Polling tick ──────────────────────────────────────────────────────────

  Future<void> _onPollTick() async {
    if (_isFetching) {
      debugPrint('[SystemProvider] tick skipped — fetch in progress');
      return;
    }
    await _fetchOnce();
  }

  // ── Core fetch ────────────────────────────────────────────────────────────

  Future<void> _fetchOnce() async {
    _isFetching = true;
    try {
      final incoming = await _service.fetchSystemData();

      // Energy accumulation (day-rollover + running totals from service).
      final withEnergy = _accumulateEnergy(incoming);

      // Log meaningful state transitions.
      _detectAndLogTransitions(withEnergy);

      // Fault-episode handling.
      if (withEnergy.status == AppConstants.systemFault) {
        _handleFaultCondition(withEnergy);
      }

      _lastSuccessfulFetch = DateTime.now();

      // Log reconnect if we were previously disconnected.
      if (!_system.isConnected) {
        _log(SystemEvent.info('Hardware reconnected'));
        _lastError = null;
        _startPolling(); // restart if it was stopped
      }

      _commit(withEnergy);
    } catch (e) {
      _handleFetchError(e);
    } finally {
      _isFetching = false;
    }
  }

  // ── Energy accumulation ───────────────────────────────────────────────────

  SystemModel _accumulateEnergy(SystemModel incoming) {
    final today = DateTime.now().day;
    double todayKwh = incoming.todayEnergyKWh;

    // Midnight rollover: reset today's counter.
    if (_lastEnergyDay != null && today != _lastEnergyDay) {
      todayKwh = 0.0;
      _log(SystemEvent.info(
        'Daily energy counter reset',
        detail: 'New calendar day: $today',
      ));
    }
    _lastEnergyDay = today;
    return incoming.copyWith(todayEnergyKWh: todayKwh);
  }

  // ── Transition detection ──────────────────────────────────────────────────

  void _detectAndLogTransitions(SystemModel next) {
    if (next.mode != _system.mode) {
      _log(SystemEvent.info('Mode: ${_system.mode} → ${next.mode}'));
    }
    if (next.topology != _system.topology) {
      _log(SystemEvent.info('Topology: ${_system.topology} → ${next.topology}'));
    }
    if (next.masterOn != _system.masterOn) {
      _log(SystemEvent.info(
          next.masterOn ? 'Master relay ENERGISED' : 'Master relay DE-ENERGISED'));
    }
    if (next.status != _system.status) {
      _log(SystemEvent(
        id: _evtId(),
        timestamp: DateTime.now(),
        severity: _statusSeverity(next.status),
        title: 'System status: ${_system.status} → ${next.status}',
      ));
    }

    // Per-panel health transitions.
    for (final np in next.panels) {
      final op = _system.panels.firstWhere(
        (p) => p.id == np.id,
        orElse: () => np,
      );
      if (np.healthStatus != op.healthStatus) {
        final sev = np.healthStatus == AppConstants.statusFault
            ? EventSeverity.fault
            : (np.healthStatus == AppConstants.statusWarning ||
                    np.healthStatus == AppConstants.statusDegraded)
                ? EventSeverity.warning
                : EventSeverity.info;
        _log(SystemEvent(
          id: _evtId(),
          timestamp: DateTime.now(),
          severity: sev,
          title: '${np.name}: ${op.healthStatus} → ${np.healthStatus}',
          detail: 'T:${np.temperature.toStringAsFixed(0)}°C  '
              'η:${np.efficiency.toStringAsFixed(0)}%',
        ));
      }
    }
  }

  EventSeverity _statusSeverity(String s) {
    switch (s) {
      case AppConstants.systemFault:   return EventSeverity.fault;
      case AppConstants.systemWarning: return EventSeverity.warning;
      default:                         return EventSeverity.info;
    }
  }

  // ── Fault condition ───────────────────────────────────────────────────────

  /// Called on every fetch where status == FAULT.
  /// Logs a critical event once per fault episode.
  /// ESP32 integration: fire an HTTP safety override here.
  void _handleFaultCondition(SystemModel faultState) {
    if (_system.status != AppConstants.systemFault) {
      _log(SystemEvent.critical(
        'FAULT — manual controls locked',
        detail: 'Fault panels: ${faultState.faultPanelCount}  '
            'total: ${faultState.faultCount}',
      ));
    }
  }

  // ── Fetch error handling ──────────────────────────────────────────────────

  void _handleFetchError(Object error) {
    debugPrint('[SystemProvider] fetch error: $error');
    final sinceLastSuccess = _lastSuccessfulFetch == null
        ? const Duration(hours: 1)
        : DateTime.now().difference(_lastSuccessfulFetch!);

    if (sinceLastSuccess.inSeconds >= AppConstants.disconnectTimeoutSeconds) {
      final wasConnected = _system.isConnected;
      if (wasConnected) {
        _log(SystemEvent.fault('Hardware disconnected', detail: error.toString()));
        _lastError = 'Connection lost — retrying…';
      }
      _commit(_system.copyWith(isConnected: false, lastUpdated: DateTime.now()));
    }
    // Errors within the tolerance window are silently absorbed.
  }

  // ── State commit (deep-equality guard) ───────────────────────────────────

  /// Replace [_system] and call [notifyListeners] only when something changed.
  void _commit(SystemModel next) {
    if (_stateEqual(_system, next)) return;
    _system = next;
    notifyListeners();
  }

  bool _stateEqual(SystemModel a, SystemModel b) {
    if (a.masterOn != b.masterOn) return false;
    if (a.mode != b.mode) return false;
    if (a.status != b.status) return false;
    if (a.topology != b.topology) return false;
    if (a.isConnected != b.isConnected) return false;
    if (a.faultCount != b.faultCount) return false;
    if ((a.totalPvPower - b.totalPvPower).abs() > 0.01) return false;
    if ((a.mpptOutputPower - b.mpptOutputPower).abs() > 0.01) return false;
    if ((a.batterySOC - b.batterySOC).abs() > 0.1) return false;
    if ((a.batteryVoltage - b.batteryVoltage).abs() > 0.05) return false;
    if ((a.loadPower - b.loadPower).abs() > 0.01) return false;
    if ((a.systemEfficiency - b.systemEfficiency).abs() > 0.1) return false;
    if ((a.todayEnergyKWh - b.todayEnergyKWh).abs() > 0.001) return false;
    if (a.uptime.inSeconds != b.uptime.inSeconds) return false;
    if (a.panels.length != b.panels.length) return false;
    for (var i = 0; i < a.panels.length; i++) {
      if (!_panelEqual(a.panels[i], b.panels[i])) return false;
    }
    return true;
  }

  bool _panelEqual(PanelModel a, PanelModel b) {
    if (a.id != b.id || a.isOn != b.isOn) return false;
    if (a.healthStatus != b.healthStatus) return false;
    if ((a.voltage - b.voltage).abs() > 0.05) return false;
    if ((a.current - b.current).abs() > 0.02) return false;
    if ((a.temperature - b.temperature).abs() > 0.5) return false;
    if ((a.efficiency - b.efficiency).abs() > 0.1) return false;
    return true;
  }

  // ── Event log ─────────────────────────────────────────────────────────────

  void _log(SystemEvent event) {
    debugPrint('[SystemProvider] $event');
    _events.insert(0, event);
    if (_events.length > AppConstants.maxEventLogSize) {
      _events.removeRange(AppConstants.maxEventLogSize, _events.length);
    }
    // No notifyListeners — events are picked up on the next _commit rebuild.
  }

  static int _evtCounter = 0;
  static String _evtId() => 'evt_${++_evtCounter}';

  // ── Guards ────────────────────────────────────────────────────────────────

  void _assertControllable({bool requireManual = false}) {
    if (!_system.isConnected) {
      throw const ControlException(
          'Hardware is disconnected. Control is unavailable.');
    }
    if (_system.status == AppConstants.systemFault) {
      throw const ControlException(
          'A fault is active. Resolve it before issuing manual commands.');
    }
    if (requireManual && _system.mode == AppConstants.modeAuto) {
      throw const ControlException(
          'System is in AUTO mode. Switch to MANUAL to control panels.');
    }
  }

  // ── Public command API ────────────────────────────────────────────────────

  /// Toggle the master relay.
  Future<void> toggleMaster() async {
    _assertControllable();
    final previous = _system;
    final newOn = !_system.masterOn;
    _commit(_system.copyWith(masterOn: newOn, lastUpdated: DateTime.now()));
    try {
      await _service.sendControlCommand(newOn ? 'master_on' : 'master_off');
      _log(SystemEvent.info(newOn ? 'Master ON' : 'Master OFF'));
    } catch (e) {
      _log(SystemEvent.warning('toggleMaster rollback', detail: '$e'));
      _lastError = 'Failed to toggle master power: $e';
      _commit(previous);
      rethrow;
    }
  }

  /// Toggle an individual panel relay.
  /// Throws [ControlException] if disconnected, faulted, or in AUTO mode.
  Future<void> togglePanel(int id) async {
    _assertControllable(requireManual: true);
    final idx = _system.panels.indexWhere((p) => p.id == id);
    if (idx == -1) throw ControlException('Panel $id not found.');
    final previous = _system;
    final panel = _system.panels[idx];
    final newOn = !panel.isOn;
    final updatedPanels = List<PanelModel>.from(_system.panels)
      ..[idx] = panel.copyWith(isOn: newOn);
    _commit(_system.copyWith(
        panels: updatedPanels, lastUpdated: DateTime.now()));
    try {
      await _service.togglePanel(id, state: newOn);
      _log(SystemEvent.info('${panel.name} → ${newOn ? 'ON' : 'OFF'}'));
    } catch (e) {
      _log(SystemEvent.warning('${panel.name} toggle rollback', detail: '$e'));
      _lastError = 'Failed to toggle ${panel.name}: $e';
      _commit(previous);
      rethrow;
    }
  }

  /// Change operation mode (AUTO / MANUAL).
  /// Always permitted if connected — escape must work even during faults.
  Future<void> setMode(String mode) async {
    if (!AppConstants.systemModes.contains(mode)) {
      throw ControlException('Unknown mode: "$mode".');
    }
    if (_system.mode == mode) return;
    if (!_system.isConnected) {
      throw const ControlException('Hardware disconnected. Cannot change mode.');
    }
    final previous = _system;
    _commit(_system.copyWith(mode: mode, lastUpdated: DateTime.now()));
    try {
      await _service.sendControlCommand('set_mode', payload: {'mode': mode});
    } catch (e) {
      _log(SystemEvent.warning('setMode rollback', detail: '$e'));
      _lastError = 'Failed to set mode: $e';
      _commit(previous);
      rethrow;
    }
  }

  /// Change the array wiring topology.
  Future<void> setTopology(String topology) async {
    if (!AppConstants.topologyModes.contains(topology)) {
      throw ControlException('Unknown topology: "$topology".');
    }
    if (_system.topology == topology) return;
    _assertControllable();
    final previous = _system;
    _commit(_system.copyWith(topology: topology, lastUpdated: DateTime.now()));
    try {
      await _service.sendControlCommand('set_topology',
          payload: {'topology': topology});
      _log(SystemEvent.info('Topology → $topology'));
    } catch (e) {
      _log(SystemEvent.warning('setTopology rollback', detail: '$e'));
      _lastError = 'Failed to set topology: $e';
      _commit(previous);
      rethrow;
    }
  }

  /// Immediately de-energise all circuits.
  ///
  /// Bypasses all guards — local safe state is committed unconditionally.
  Future<void> emergencyShutdown() async {
    _commit(_system.copyWith(masterOn: false, lastUpdated: DateTime.now()));
    _log(SystemEvent.critical('EMERGENCY SHUTDOWN initiated'));
    _stopPolling();
    try {
      await _service.sendControlCommand('emergency_shutdown');
      _log(SystemEvent.critical('EMERGENCY SHUTDOWN acknowledged'));
    } catch (e) {
      // Do NOT revert — maintain safe state regardless of ACK failure.
      _log(SystemEvent.critical('EMERGENCY SHUTDOWN: HW ACK failed', detail: '$e'));
      _lastError = 'Emergency command not acknowledged: $e';
      notifyListeners(); // surface error even without a state change
    }
    // Restart polling after 3 s to reflect de-energised hardware state.
    Future.delayed(const Duration(seconds: 3), _startPolling);
  }

  /// Manual refresh — e.g. from pull-to-refresh.
  Future<void> refresh() async {
    if (_isFetching) return;
    await _fetchOnce();
  }

  /// Clear one-shot error message.
  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/widgets/alerts_card.dart'] = r"""
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/system_event.dart';

/// Collapsible alerts & event log — driven by [SystemEvent] objects produced
/// exclusively by [SystemProvider].  Widgets never generate event data.
class AlertsCard extends StatefulWidget {
  final List<SystemEvent> events;
  const AlertsCard({super.key, required this.events});

  @override
  State<AlertsCard> createState() => _AlertsCardState();
}

class _AlertsCardState extends State<AlertsCard> {
  bool _expanded = true; // open by default so operators notice faults

  @override
  Widget build(BuildContext context) {
    final events = widget.events.take(10).toList();
    final badgeColor = _badgeColor(events);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Column(
        children: [
          // Header / toggle
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.notifications_outlined,
                      size: 14, color: AppColors.slate500),
                  const SizedBox(width: 8),
                  const Text('ALERTS & EVENTS',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate500,
                          letterSpacing: 1.2)),
                  const Spacer(),
                  if (events.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('${events.length}',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: badgeColor)),
                    ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down,
                        size: 18, color: AppColors.slate500),
                  ),
                ],
              ),
            ),
          ),

          // Event list
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState:
                _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: events.isEmpty
                ? const Padding(
                    padding: EdgeInsets.only(left: 16, right: 16, bottom: 12),
                    child: Row(children: [
                      Icon(Icons.check_circle_outline,
                          size: 13, color: AppColors.neonGreen),
                      SizedBox(width: 8),
                      Text('All systems nominal',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.slate300)),
                    ]),
                  )
                : Padding(
                    padding: const EdgeInsets.only(
                        left: 16, right: 16, bottom: 12),
                    child: Column(
                      children: events.map((e) => _EventRow(event: e)).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Color _badgeColor(List<SystemEvent> evts) {
    if (evts.any((e) =>
        e.severity == EventSeverity.critical ||
        e.severity == EventSeverity.fault)) return AppColors.red400;
    if (evts.any((e) => e.severity == EventSeverity.warning)) {
      return AppColors.amber;
    }
    return AppColors.neonGreen;
  }
}

// ── Event row ─────────────────────────────────────────────────────────────────

class _EventRow extends StatelessWidget {
  final SystemEvent event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(event.severity);
    final icon = _severityIcon(event.severity);
    final diff = DateTime.now().difference(event.timestamp);
    final ts = diff.inSeconds < 60
        ? '${diff.inSeconds}s ago'
        : diff.inMinutes < 60
            ? '${diff.inMinutes}m ago'
            : '${diff.inHours}h ago';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 13, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.slate300)),
                if (event.detail != null)
                  Text(event.detail!,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.slate500)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(ts,
              style: const TextStyle(fontSize: 10, color: AppColors.slate600)),
        ],
      ),
    );
  }

  static Color _severityColor(EventSeverity s) {
    switch (s) {
      case EventSeverity.critical: return AppColors.red400;
      case EventSeverity.fault:    return AppColors.red400;
      case EventSeverity.warning:  return AppColors.amber;
      case EventSeverity.info:     return AppColors.slate400;
    }
  }

  static IconData _severityIcon(EventSeverity s) {
    switch (s) {
      case EventSeverity.critical: return Icons.emergency;
      case EventSeverity.fault:    return Icons.bolt_outlined;
      case EventSeverity.warning:  return Icons.warning_amber_outlined;
      case EventSeverity.info:     return Icons.info_outline;
    }
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/screens/home_screen.dart'] = r"""
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';
import '../widgets/status_banner.dart';
import '../widgets/master_control_card.dart';
import '../widgets/power_flow_widget.dart';
import '../widgets/panel_card.dart';
import '../widgets/system_summary_card.dart';
import '../widgets/alerts_card.dart';

/// Solar Intelligence Control Centre — the primary operational screen.
///
/// Sections (top → bottom):
///   1. StatusBanner          — live condition + mode + uptime
///   2. ControlDisabledBanner — shown on fault / disconnect
///   3. MasterControlCard     — power, mode, topology, emergency stop
///   4. PowerFlowWidget       — PV → MPPT → Battery → Load
///   5. Panel Control Grid    — per-panel telemetry & toggle
///   6. SystemSummaryCard     — energy & power metrics
///   7. AlertsCard            — real event log from SystemProvider
class HomeScreen extends StatefulWidget {
  final Function(String) setActiveScreen;
  const HomeScreen({super.key, required this.setActiveScreen});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Execute a provider command; surface [ControlException] as a SnackBar.
  /// No other async logic lives in the widget layer.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on ControlException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message,
              style: const TextStyle(color: Colors.white, fontSize: 13)),
          backgroundColor: AppColors.red800,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'DISMISS',
            textColor: AppColors.red200,
            onPressed: () {},
          ),
        ),
      );
    } catch (_) {
      // Non-control errors are logged by the provider; the UI stays stable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SystemProvider>();
    final s = provider.system;
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final isDesktop =
        MediaQuery.of(context).size.width >= AppConstants.desktopBreakpoint;

    // Panel toggles are only active in MANUAL mode without a fault.
    final controlsEnabled = s.isConnected &&
        s.status != AppConstants.systemFault &&
        s.mode == AppConstants.modeManual;

    // Surface provider rollback errors once via SnackBar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final err = provider.lastError;
      if (err != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err,
                style: const TextStyle(color: Colors.white, fontSize: 13)),
            backgroundColor: AppColors.slate700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
        provider.clearError();
      }
    });

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Status Banner
          StatusBanner(
            systemStatus: s.status,
            isConnected: s.isConnected,
            mode: s.mode,
            uptime: s.uptime,
            lastUpdated: s.lastUpdated,
          ),
          const SizedBox(height: 12),

          // 2. Control-disabled warning
          if (!s.isConnected || s.status == AppConstants.systemFault)
            _ControlDisabledBanner(
              isDisconnected: !s.isConnected,
              isFault: s.status == AppConstants.systemFault,
            ),
          if (!s.isConnected || s.status == AppConstants.systemFault)
            const SizedBox(height: 12),

          // Wide layout (tablet / desktop)
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: isDesktop ? 380 : 320,
                  child: Column(
                    children: [
                      _buildMasterCard(s, provider),
                      const SizedBox(height: 12),
                      PowerFlowWidget(system: s),
                      const SizedBox(height: 12),
                      AlertsCard(events: provider.events),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      _PanelGrid(
                        panels: s.panels,
                        controlsEnabled: controlsEnabled,
                        cols: 2,
                        onToggle: (id) => _run(() => provider.togglePanel(id)),
                      ),
                      const SizedBox(height: 12),
                      SystemSummaryCard(system: s),
                    ],
                  ),
                ),
              ],
            )
          else
            // Mobile single column
            Column(
              children: [
                _buildMasterCard(s, provider),
                const SizedBox(height: 12),
                PowerFlowWidget(system: s),
                const SizedBox(height: 12),
                _PanelGrid(
                  panels: s.panels,
                  controlsEnabled: controlsEnabled,
                  cols: 2,
                  onToggle: (id) => _run(() => provider.togglePanel(id)),
                ),
                const SizedBox(height: 12),
                SystemSummaryCard(system: s),
                const SizedBox(height: 12),
                AlertsCard(events: provider.events),
              ],
            ),

          const SizedBox(height: 12),
          _QuickNav(setActiveScreen: widget.setActiveScreen),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMasterCard(dynamic s, SystemProvider provider) {
    return MasterControlCard(
      masterOn: s.masterOn as bool,
      mode: s.mode as String,
      topology: s.topology as String,
      controlsEnabled:
          (s.isConnected as bool) && s.status != AppConstants.systemFault,
      onMasterToggle: () => _run(provider.toggleMaster),
      onModeChange: (m) => _run(() => provider.setMode(m)),
      onTopologyChange: (t) => _run(() => provider.setTopology(t)),
      onEmergencyShutdown: () => _run(provider.emergencyShutdown),
    );
  }
}

// ── Control Disabled Banner ───────────────────────────────────────────────────

class _ControlDisabledBanner extends StatelessWidget {
  final bool isDisconnected, isFault;
  const _ControlDisabledBanner(
      {required this.isDisconnected, required this.isFault});

  @override
  Widget build(BuildContext context) {
    final color = isFault ? AppColors.red500 : AppColors.amber;
    final msg = isFault
        ? 'FAULT DETECTED — All controls locked for safety'
        : 'HARDWARE DISCONNECTED — Control Disabled';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(isFault ? Icons.emergency : Icons.wifi_off,
              size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(msg,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.3)),
          ),
        ],
      ),
    );
  }
}

// ── Panel Grid ────────────────────────────────────────────────────────────────

class _PanelGrid extends StatelessWidget {
  final List panels;
  final bool controlsEnabled;
  final int cols;
  final void Function(int id) onToggle;

  const _PanelGrid({
    required this.panels,
    required this.controlsEnabled,
    required this.cols,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (panels.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.dark800,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.dark600),
        ),
        child: const Center(
          child: Text('No panels detected',
              style: TextStyle(color: AppColors.slate500, fontSize: 13)),
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < panels.length; i += cols) {
      final cells = <Widget>[];
      for (var j = 0; j < cols && i + j < panels.length; j++) {
        if (j > 0) cells.add(const SizedBox(width: 10));
        final p = panels[i + j];
        cells.add(Expanded(
          child: PanelCard(
            panel: p,
            controlsEnabled: controlsEnabled,
            onToggle: () => onToggle(p.id as int),
          ),
        ));
      }
      // Pad incomplete last row.
      final inRow = (panels.length - i).clamp(0, cols);
      for (var k = inRow; k < cols; k++) {
        cells.add(const SizedBox(width: 10));
        cells.add(const Expanded(child: SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start, children: cells));
    }
    return Column(children: rows);
  }
}

// ── Quick Nav ─────────────────────────────────────────────────────────────────

class _QuickNav extends StatelessWidget {
  final Function(String) setActiveScreen;
  const _QuickNav({required this.setActiveScreen});

  @override
  Widget build(BuildContext context) {
    final items = [
      _QN('analytics', Icons.bar_chart_outlined, 'Analytics'),
      _QN('ai', Icons.psychology_outlined, 'AI'),
      _QN('health', Icons.monitor_heart_outlined, 'Health'),
      _QN('settings', Icons.settings_outlined, 'Settings'),
    ];
    return Row(
      children: items.map((item) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: item == items.last ? 0 : 8),
            child: GestureDetector(
              onTap: () => setActiveScreen(item.id),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.dark800,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.dark600),
                ),
                child: Column(
                  children: [
                    Icon(item.icon, size: 18, color: AppColors.slate400),
                    const SizedBox(height: 4),
                    Text(item.label,
                        style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.slate500,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QN {
  final String id, label;
  final IconData icon;
  const _QN(this.id, this.icon, this.label);
}
"""

for rel, content in FILES.items():
    full = os.path.join(BASE, rel)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, 'w') as f:
        f.write(content.lstrip('\n'))
    print(f'  wrote {rel} ({len(content)} chars)')

print('\nDone.')
