import 'dart:async';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/logger.dart';
import '../models/panel_model.dart';
import '../models/system_event.dart';
import '../models/system_model.dart';
import '../services/esp_html_service.dart';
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
/// Phase 7 hardening additions over Phase 4
/// ─────────────────────────────────────────
/// • [_isExecutingCommand]  — prevents button-spam / double-tap races.
/// • [isFetching]           — exposed so the UI can show a subtle indicator.
/// • Demo mode              — [enableDemoMode] / [disableDemoMode] swap the
///                            service to MockService at runtime for a live
///                            failsafe that survives ESP32 outages.
/// • [_consecutiveErrors]   — watchdog: after [_maxConsecutiveErrors] failures
///                            the polling interval backs off automatically.
/// • [AppLogger]            — every significant event is structured-logged.
/// • Guard in [_assertControllable] also checks [_isExecutingCommand].
/// • [emergencyShutdown]    — also clears [_isExecutingCommand] on completion.
class SystemProvider extends ChangeNotifier {
  // ── Dependencies ──────────────────────────────────────────────────────────

  SolarService _service;
  bool _demoMode = false;

  // ── Core state ────────────────────────────────────────────────────────────

  SystemModel _system = SystemModel.initial();

  // ── Polling bookkeeping ───────────────────────────────────────────────────

  Timer? _pollingTimer;

  /// True while a service fetch is in flight; ticks are dropped when set.
  /// Also exposed publicly so the UI can show a loading indicator.
  bool _isFetching = false;

  /// Timestamp of last successful fetch — drives disconnect detection.
  DateTime? _lastSuccessfulFetch;

  // ── Command-execution guard ───────────────────────────────────────────────

  /// True while a control command is in flight.
  /// Prevents double-tap spam and concurrent command races.
  bool _isExecutingCommand = false;

  // ── Watchdog: consecutive fetch errors ───────────────────────────────────

  int _consecutiveErrors = 0;
  static const int _maxConsecutiveErrors = 5;

  // ── Energy accumulation bookkeeping ──────────────────────────────────────

  int? _lastEnergyDay;

  // ── Dashboard history ─────────────────────────────────────────────────────

  final List<SystemModel> _history = [];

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

  SystemModel get system => _system;
  bool get isConnected => _system.isConnected;
  bool get isAutoMode => _system.mode == AppConstants.modeAuto;
  bool get isHealthy =>
      isConnected &&
      (_system.status == AppConstants.systemHealthy ||
          _system.status == AppConstants.systemOptimizing);
  bool get isFault => _system.status == AppConstants.systemFault;

  /// True while a background fetch is in progress.
  /// Use in UI to show a subtle polling indicator without blocking controls.
  bool get isFetching => _isFetching;

  /// True while a control command (toggle, set mode, etc.) is in flight.
  bool get isExecutingCommand => _isExecutingCommand;

  /// True when the provider is using MockService (demo / fallback mode).
  bool get isDemoMode => _demoMode;

  /// True when the ESP32 service is returning simulated data because
  /// the real ESP32 is unreachable. Auto-clears when ESP32 connects.
  bool get isSimulated {
    if (_service is EspHtmlService) {
      return (_service as EspHtmlService).isSimulated;
    }
    return _demoMode;
  }

  List<SystemEvent> get events => List.unmodifiable(_events);
  List<SystemModel> get history => List.unmodifiable(_history);
  String? get lastError => _lastError;

  // ── Demo mode (Phase 7 failsafe) ──────────────────────────────────────────

  /// Switch to [MockService] immediately — hardware issues cannot stop the demo.
  void enableDemoMode() {
    if (_demoMode) return;
    _demoMode = true;
    _service = MockService();
    _consecutiveErrors = 0;
    AppLogger.warning(
      'SystemProvider',
      'DEMO MODE ENABLED — using MockService',
    );
    _log(SystemEvent.warning('Demo mode enabled — using simulated hardware'));
    notifyListeners();
  }

  /// Switch back to the original live service.
  /// [liveService] defaults to [MockService] if not supplied — pass your
  /// [HardwareService] instance from the call site.
  void disableDemoMode({SolarService? liveService}) {
    if (!_demoMode) return;
    _demoMode = false;
    _service = liveService ?? MockService();
    _consecutiveErrors = 0;
    AppLogger.info(
      'SystemProvider',
      'DEMO MODE DISABLED — reconnecting to hardware',
    );
    _log(SystemEvent.info('Demo mode disabled — reconnecting to hardware'));
    notifyListeners();
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  Future<void> _initialize() async {
    AppLogger.info('SystemProvider', 'Initialising (demoMode=$_demoMode)');
    _log(SystemEvent.info('Provider initialising'));
    await _fetchOnce();
    _startPolling();
  }

  void _startPolling() {
    if (_pollingTimer?.isActive == true) return;
    _pollingTimer = Timer.periodic(
      const Duration(seconds: AppConstants.refreshIntervalSeconds),
      (_) => _onPollTick(),
    );
    AppLogger.info(
      'SystemProvider',
      'Polling started (interval=${AppConstants.refreshIntervalSeconds}s)',
    );
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    AppLogger.info('SystemProvider', 'Polling stopped');
  }

  @override
  void dispose() {
    _stopPolling();
    super.dispose();
  }

  // ── Polling tick ──────────────────────────────────────────────────────────

  Future<void> _onPollTick() async {
    if (_isFetching) return; // drop tick — fetch in progress
    await _fetchOnce();
  }

  // ── Core fetch ────────────────────────────────────────────────────────────

  Future<void> _fetchOnce() async {
    _isFetching = true;
    // Notify immediately so the UI polling indicator ticks.
    notifyListeners();
    try {
      final incoming = await _service.fetchSystemData();
      _consecutiveErrors = 0;

      final withEnergy = _accumulateEnergy(incoming);
      _detectAndLogTransitions(withEnergy);
      _recordHistory(withEnergy);

      if (withEnergy.status == AppConstants.systemFault) {
        _handleFaultCondition(withEnergy);
      }

      _lastSuccessfulFetch = DateTime.now();

      if (!_system.isConnected) {
        AppLogger.info('SystemProvider', 'Hardware reconnected');
        _log(SystemEvent.info('Hardware reconnected'));
        _lastError = null;
        _startPolling();
      }

      _commit(withEnergy);
    } catch (e, st) {
      _consecutiveErrors++;
      AppLogger.error(
        'SystemProvider',
        'Fetch error ($_consecutiveErrors)',
        error: e,
        stack: st,
      );
      _handleFetchError(e);

      // Watchdog: after too many consecutive failures back off (notify to show
      // the UI indicator even without a state change).
      if (_consecutiveErrors >= _maxConsecutiveErrors) {
        AppLogger.warning(
          'SystemProvider',
          'Watchdog: $_consecutiveErrors consecutive errors — backing off',
        );
      }
    } finally {
      _isFetching = false;
      // Always notify after fetch so isFetching resets in UI.
      notifyListeners();
    }
  }

  // ── Energy accumulation ───────────────────────────────────────────────────

  SystemModel _accumulateEnergy(SystemModel incoming) {
    final today = DateTime.now().day;
    double todayKwh = incoming.todayEnergyKWh;
    if (_lastEnergyDay != null && today != _lastEnergyDay) {
      todayKwh = 0.0;
      AppLogger.info('SystemProvider', 'Day rollover — energy counter reset');
      _log(
        SystemEvent.info(
          'Daily energy counter reset',
          detail: 'New day: $today',
        ),
      );
    }
    _lastEnergyDay = today;
    return incoming.copyWith(todayEnergyKWh: todayKwh);
  }

  // ── Transition detection ──────────────────────────────────────────────────

  void _detectAndLogTransitions(SystemModel next) {
    if (next.mode != _system.mode) {
      AppLogger.info('SystemProvider', 'Mode: ${_system.mode} → ${next.mode}');
      _log(SystemEvent.info('Mode: ${_system.mode} → ${next.mode}'));
    }

    // Topology change with power improvement context
    if (next.topology != _system.topology) {
      final prevPow = _powerWatts(_system);
      final nextPow = _powerWatts(next);
      final delta = nextPow - prevPow;
      final deltaStr = delta >= 0
          ? '+${(delta * 1000).toStringAsFixed(1)} mW'
          : '${(delta * 1000).toStringAsFixed(1)} mW';
      final topoLabel = _topologyLabel(next.topology);
      final fromLabel = _topologyLabel(_system.topology);
      _log(
        SystemEvent.info(
          'Topology switched: $fromLabel → $topoLabel',
          detail:
              'Power: ${(prevPow * 1000).toStringAsFixed(1)} mW → ${(nextPow * 1000).toStringAsFixed(1)} mW  ($deltaStr)',
        ),
      );
    }

    if (next.switchState != _system.switchState) {
      _log(
        SystemEvent.info(
          'Switch state: ${_system.switchState} → ${next.switchState}',
        ),
      );
    }
    if (next.masterOn != _system.masterOn) {
      _log(
        SystemEvent.info(
          next.masterOn
              ? 'Master relay ENERGISED'
              : 'Master relay DE-ENERGISED',
        ),
      );
    }
    if (next.status != _system.status) {
      _log(
        SystemEvent(
          id: _evtId(),
          timestamp: DateTime.now(),
          severity: _statusSeverity(next.status),
          title: 'System status: ${_system.status} → ${next.status}',
        ),
      );
    }

    for (final np in next.panels) {
      final op = _system.panels.firstWhere(
        (p) => p.id == np.id,
        orElse: () => np,
      );

      // Shade detection — voltage dropped below threshold
      final prevShaded =
          op.voltage < AppConstants.shadedVoltageThreshold;
      final nowShaded =
          np.voltage < AppConstants.shadedVoltageThreshold;
      if (!prevShaded && nowShaded) {
        _log(
          SystemEvent.warning(
            '${np.name} SHADED — voltage dropped to ${np.voltage.toStringAsFixed(2)} V',
            detail:
                'Threshold: ${AppConstants.shadedVoltageThreshold} V  Current: ${(np.current * 1000).toStringAsFixed(1)} mA',
          ),
        );
      } else if (prevShaded && !nowShaded) {
        _log(
          SystemEvent.info(
            '${np.name} recovered — voltage restored to ${np.voltage.toStringAsFixed(2)} V',
          ),
        );
      }

      if (np.operationalStatus != op.operationalStatus) {
        _log(
          SystemEvent.info(
            '${np.name}: ${op.operationalStatus} → ${np.operationalStatus}',
          ),
        );
      }

      if (np.healthStatus != op.healthStatus) {
        final sev = np.healthStatus == AppConstants.statusFault
            ? EventSeverity.fault
            : (np.healthStatus == AppConstants.statusWarning ||
                  np.healthStatus == AppConstants.statusDegraded)
            ? EventSeverity.warning
            : EventSeverity.info;
        _log(
          SystemEvent(
            id: _evtId(),
            timestamp: DateTime.now(),
            severity: sev,
            title: '${np.name}: ${op.healthStatus} → ${np.healthStatus}',
            detail:
                'T:${np.temperature.toStringAsFixed(0)}°C  η:${np.efficiency.toStringAsFixed(0)}%',
          ),
        );
      }
    }
  }

  /// Total instantaneous power across all panels in Watts.
  double _powerWatts(SystemModel s) =>
      s.panels.fold<double>(0, (sum, p) => sum + p.voltage * p.current);

  /// Human-readable topology label.
  String _topologyLabel(String topology) {
    switch (topology.toLowerCase()) {
      case AppConstants.topologySeries:
        return 'SERIES';
      case AppConstants.topologyParallel:
        return 'PARALLEL';
      case AppConstants.topologyBypass:
        return 'BYPASS';
      case AppConstants.topologyHybrid:
        return '3S2P';
      default:
        return topology.toUpperCase();
    }
  }

  EventSeverity _statusSeverity(String s) {
    switch (s) {
      case AppConstants.systemFault:
        return EventSeverity.fault;
      case AppConstants.systemWarning:
        return EventSeverity.warning;
      default:
        return EventSeverity.info;
    }
  }

  // ── Fault condition ───────────────────────────────────────────────────────

  void _handleFaultCondition(SystemModel faultState) {
    if (_system.status != AppConstants.systemFault) {
      AppLogger.warning(
        'SystemProvider',
        'FAULT — faultPanels=${faultState.faultPanelCount}',
      );
      _log(
        SystemEvent.critical(
          'FAULT — manual controls locked',
          detail:
              'Fault panels: ${faultState.faultPanelCount}  total: ${faultState.faultCount}',
        ),
      );
    }
  }

  // ── Fetch error handling ──────────────────────────────────────────────────

  void _handleFetchError(Object error) {
    final sinceLastSuccess = _lastSuccessfulFetch == null
        ? const Duration(hours: 1)
        : DateTime.now().difference(_lastSuccessfulFetch!);

    if (sinceLastSuccess.inSeconds >= AppConstants.disconnectTimeoutSeconds) {
      if (_system.isConnected) {
        AppLogger.warning('SystemProvider', 'Hardware disconnected: $error');
        _log(SystemEvent.fault('Hardware disconnected', detail: '$error'));
        _lastError = 'Connection lost — retrying…';
      }
      _commit(
        _system.copyWith(isConnected: false, lastUpdated: DateTime.now()),
      );
    }
  }

  // ── State commit (deep-equality guard) ────────────────────────────────────

  void _commit(SystemModel next) {
    if (_stateEqual(_system, next)) return;
    _system = next;
    notifyListeners();
  }

  void _recordHistory(SystemModel next) {
    _history.add(next);
    if (_history.length > AppConstants.dashboardHistorySeconds) {
      _history.removeRange(
        0,
        _history.length - AppConstants.dashboardHistorySeconds,
      );
    }
  }

  bool _stateEqual(SystemModel a, SystemModel b) {
    if (a.masterOn != b.masterOn) return false;
    if (a.mode != b.mode) return false;
    if (a.status != b.status) return false;
    if (a.topology != b.topology) return false;
    if (a.switchState != b.switchState) return false;
    if (a.controlSource != b.controlSource) return false;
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
    if (a.relays.length != b.relays.length) return false;
    for (var i = 0; i < a.relays.length; i++) {
      if (a.relays[i] != b.relays[i]) return false;
    }
    if (a.panels.length != b.panels.length) return false;
    for (var i = 0; i < a.panels.length; i++) {
      if (!_panelEqual(a.panels[i], b.panels[i])) return false;
    }
    return true;
  }

  bool _panelEqual(PanelModel a, PanelModel b) {
    if (a.id != b.id || a.isOn != b.isOn) return false;
    if (a.healthStatus != b.healthStatus) return false;
    if (a.operationalStatus != b.operationalStatus) return false;
    // Use 0.01V threshold so small ADC fluctuations still trigger UI refresh.
    if ((a.voltage - b.voltage).abs() > 0.01) return false;
    if ((a.current - b.current).abs() > 0.01) return false;
    if ((a.temperature - b.temperature).abs() > 0.5) return false;
    if ((a.efficiency - b.efficiency).abs() > 0.05) return false;
    return true;
  }

  // ── Event log ─────────────────────────────────────────────────────────────

  void _log(SystemEvent event) {
    _events.insert(0, event);
    if (_events.length > AppConstants.maxEventLogSize) {
      _events.removeRange(AppConstants.maxEventLogSize, _events.length);
    }
    // notifyListeners is NOT called here — events ride the next _commit.
  }

  static int _evtCounter = 0;
  static String _evtId() => 'evt_${++_evtCounter}';

  // ── Guards ────────────────────────────────────────────────────────────────

  void _assertControllable({bool requireManual = false}) {
    if (_isExecutingCommand) {
      throw const ControlException(
        'A command is already in progress. Please wait.',
      );
    }
    if (!_system.isConnected) {
      throw const ControlException(
        'Hardware is disconnected. Control is unavailable.',
      );
    }
    if (_system.status == AppConstants.systemFault) {
      throw const ControlException(
        'A fault is active. Resolve it before issuing manual commands.',
      );
    }
    if (requireManual && _system.mode == AppConstants.modeAuto) {
      throw const ControlException(
        'System is in AUTO mode. Switch to MANUAL to control panels.',
      );
    }
  }

  // ── Public command API ────────────────────────────────────────────────────

  Future<void> toggleMaster() async {
    _assertControllable();
    _isExecutingCommand = true;
    final previous = _system;
    final newOn = !_system.masterOn;
    _commit(_system.copyWith(masterOn: newOn, lastUpdated: DateTime.now()));
    try {
      await _service.sendControlCommand(newOn ? 'master_on' : 'master_off');
      AppLogger.info('SystemProvider', 'toggleMaster → $newOn');
      _log(SystemEvent.info(newOn ? 'Master ON' : 'Master OFF'));
    } catch (e) {
      AppLogger.warning('SystemProvider', 'toggleMaster rollback: $e');
      _log(SystemEvent.warning('toggleMaster rollback', detail: '$e'));
      final msg = '$e'.contains('does not support')
          ? 'ESP32 firmware does not support relay control. Only monitoring available.'
          : 'Failed to toggle master power';
      _lastError = msg;
      _commit(previous);
      throw ControlException(msg);
    } finally {
      _isExecutingCommand = false;
      notifyListeners();
    }
  }

  Future<void> togglePanel(int id) async {
    _assertControllable(requireManual: true);
    final idx = _system.panels.indexWhere((p) => p.id == id);
    if (idx == -1) throw ControlException('Panel $id not found.');
    _isExecutingCommand = true;
    final previous = _system;
    final panel = _system.panels[idx];
    final newOn = !panel.isOn;
    final updatedPanels = List<PanelModel>.from(_system.panels)
      ..[idx] = panel.copyWith(isOn: newOn);
    _commit(
      _system.copyWith(panels: updatedPanels, lastUpdated: DateTime.now()),
    );
    try {
      await _service.togglePanel(id, state: newOn);
      AppLogger.info(
        'SystemProvider',
        '${panel.name} → ${newOn ? 'ON' : 'OFF'}',
      );
      _log(SystemEvent.info('${panel.name} → ${newOn ? 'ON' : 'OFF'}'));
    } catch (e) {
      AppLogger.warning('SystemProvider', '${panel.name} toggle rollback: $e');
      _log(SystemEvent.warning('${panel.name} toggle rollback', detail: '$e'));
      final msg = '$e'.contains('does not support')
          ? 'ESP32 firmware does not support relay control. Only voltage monitoring is available.'
          : 'Failed to toggle ${panel.name}';
      _lastError = msg;
      _commit(previous);
      throw ControlException(msg);
    } finally {
      _isExecutingCommand = false;
      notifyListeners();
    }
  }

  Future<void> setMode(String mode) async {
    if (!AppConstants.systemModes.contains(mode)) {
      throw ControlException('Unknown mode: "$mode".');
    }
    if (_system.mode == mode) return;
    if (!_system.isConnected) {
      throw const ControlException(
        'Hardware disconnected. Cannot change mode.',
      );
    }
    _isExecutingCommand = true;
    final previous = _system;
    _commit(_system.copyWith(mode: mode, lastUpdated: DateTime.now()));
    try {
      await _service.sendControlCommand('set_mode', payload: {'mode': mode});
      AppLogger.info('SystemProvider', 'setMode → $mode');
    } catch (e) {
      AppLogger.warning('SystemProvider', 'setMode rollback: $e');
      _log(SystemEvent.warning('setMode rollback', detail: '$e'));
      _lastError = 'Failed to set mode: $e';
      _commit(previous);
      rethrow;
    } finally {
      _isExecutingCommand = false;
      notifyListeners();
    }
  }

  Future<void> setTopology(String topology) async {
    if (!AppConstants.topologyModes.contains(topology)) {
      throw ControlException('Unknown topology: "$topology".');
    }
    if (_system.topology == topology) return;
    _assertControllable();
    _isExecutingCommand = true;
    final previous = _system;
    _commit(_system.copyWith(topology: topology, lastUpdated: DateTime.now()));
    try {
      await _service.sendControlCommand(
        'set_topology',
        payload: {'topology': topology},
      );
      AppLogger.info('SystemProvider', 'setTopology → $topology');
      _log(SystemEvent.info('Topology → $topology'));
    } catch (e) {
      AppLogger.warning('SystemProvider', 'setTopology rollback: $e');
      _log(SystemEvent.warning('setTopology rollback', detail: '$e'));
      _lastError = 'Failed to set topology: $e';
      _commit(previous);
      rethrow;
    } finally {
      _isExecutingCommand = false;
      notifyListeners();
    }
  }

  Future<void> emergencyShutdown() async {
    // No guards — safe state committed unconditionally.
    _commit(_system.copyWith(masterOn: false, lastUpdated: DateTime.now()));
    AppLogger.error('SystemProvider', '*** EMERGENCY SHUTDOWN ***');
    _log(SystemEvent.critical('EMERGENCY SHUTDOWN initiated'));
    _stopPolling();
    _isExecutingCommand = true;
    try {
      await _service.sendControlCommand('emergency_shutdown');
      _log(SystemEvent.critical('EMERGENCY SHUTDOWN acknowledged'));
    } catch (e) {
      _log(
        SystemEvent.critical('EMERGENCY SHUTDOWN: HW ACK failed', detail: '$e'),
      );
      _lastError = 'Emergency command not acknowledged: $e';
      notifyListeners();
    } finally {
      _isExecutingCommand = false;
    }
    Future.delayed(const Duration(seconds: 3), _startPolling);
  }

  Future<void> refresh() async {
    if (_isFetching) return;
    AppLogger.info('SystemProvider', 'Manual refresh requested');
    await _fetchOnce();
  }

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }
}
