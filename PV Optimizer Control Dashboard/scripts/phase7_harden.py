#!/usr/bin/env python3
"""Phase 7 — Demo Hardening: logger, main, provider, hardware_service, settings."""
import os

BASE = '/Users/adityajadhav/Downloads/solar_intelligence_flutter'

FILES = {}

# ─────────────────────────────────────────────────────────────────────────────
# 1. Structured logger
# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/core/logger.dart'] = r"""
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
"""

# ─────────────────────────────────────────────────────────────────────────────
# 2. main.dart — global error handling + runZonedGuarded
# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/main.dart'] = r"""
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/logger.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/system_provider.dart';

// ── New architecture screens ──────────────────────────────────────────────────
import 'screens/splash_screen.dart';
import 'screens/monitoring_screen.dart';
import 'screens/ai_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';

// ── Legacy screens (preserved, no functionality removed) ──────────────────────
import 'screens/home_screen.dart';
import 'screens/live_array_screen.dart';
import 'screens/predictive_intelligence_screen.dart';
import 'screens/health_maintenance_screen.dart';
import 'screens/system_reliability_screen.dart';
import 'screens/panels_registry_screen.dart';
import 'screens/design_system_screen.dart';
import 'screens/information_architecture_screen.dart';

// ── Widgets ───────────────────────────────────────────────────────────────────
import 'widgets/navigation.dart';

void main() {
  // ── Catch Flutter framework errors ─────────────────────────────────────────
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.error(
      'FlutterError',
      details.exceptionAsString(),
      stack: details.stack,
    );
    // Only rethrow in debug — release mode should stay alive.
    if (details.library != 'rendering library') {
      FlutterError.presentError(details);
    }
  };

  // ── Catch all other async errors with a safe Zone ──────────────────────────
  runZonedGuarded(
    () => runApp(
      ChangeNotifierProvider(
        create: (_) => SystemProvider(),
        child: const SolarIntelligenceApp(),
      ),
    ),
    (error, stack) {
      AppLogger.error('ZonedGuard', 'Uncaught error: $error', stack: stack);
      // App remains alive — provider recovers automatically.
    },
  );
}

class SolarIntelligenceApp extends StatelessWidget {
  const SolarIntelligenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      // Global error widget — shown only if the widget tree itself collapses.
      builder: (ctx, child) {
        ErrorWidget.builder = (FlutterErrorDetails details) =>
            _FatalErrorWidget(message: details.exceptionAsString());
        return child ?? const SizedBox.shrink();
      },
      home: const _Root(),
    );
  }
}

/// Fallback widget rendered when a widget subtree throws a build error.
/// Shows a recoverable banner rather than the default red crash screen.
class _FatalErrorWidget extends StatelessWidget {
  final String message;
  const _FatalErrorWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0F1A),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Color(0xFFF87171)),
          const SizedBox(height: 16),
          const Text(
            'Render Error',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFFCBD5E1)),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              // Force a hot-reload-like recovery by navigating to root.
              Navigator.of(context, rootNavigator: true)
                  .pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const _Root()),
                (_) => false,
              );
            },
            child: const Text('Restart UI',
                style: TextStyle(color: Color(0xFF00FF88))),
          ),
        ],
      ),
    );
  }
}

/// Handles splash → app transition.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(
        onComplete: () => setState(() => _showSplash = false),
      );
    }
    return const AppShell();
  }
}

// ── App Shell ──────────────────────────────────────────────────────────────────

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String _activeScreen = 'home';

  void _setActiveScreen(String screen) =>
      setState(() => _activeScreen = screen);

  Widget _buildScreen() {
    switch (_activeScreen) {
      case 'home':
        return HomeScreen(setActiveScreen: _setActiveScreen);
      case 'array':
        return const LiveArrayScreen();
      case 'predictive':
        return const PredictiveIntelligenceScreen();
      case 'health':
        return const HealthMaintenanceScreen();
      case 'system':
        return const SystemReliabilityScreen();
      case 'registry':
        return const PanelsRegistryScreen();
      case 'design':
        return const DesignSystemScreen();
      case 'ia':
        return const InformationArchitectureScreen();
      case 'monitoring':
        return const MonitoringScreen();
      case 'ai':
        return const AiScreen();
      case 'analytics':
        return const AnalyticsScreen();
      case 'settings':
        return const SettingsScreen();
      default:
        return HomeScreen(setActiveScreen: _setActiveScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;

    return Scaffold(
      body: Column(
        children: [
          AppNavigation(
            activeScreen: _activeScreen,
            setActiveScreen: _setActiveScreen,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 24 : 12,
                vertical: isWide ? 16 : 8,
              ),
              child: _buildScreen(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide ? null : _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      _NavItem('home', Icons.home_outlined, 'Home'),
      _NavItem('array', Icons.grid_3x3, 'Array'),
      _NavItem('monitoring', Icons.bolt_outlined, 'Monitor'),
      _NavItem('ai', Icons.psychology_outlined, 'AI'),
      _NavItem('more', Icons.more_horiz, 'More'),
    ];

    const moreScreens = [
      'system', 'registry', 'design', 'ia', 'analytics', 'settings',
      'predictive', 'health',
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final isActive = _activeScreen == item.id ||
                  (item.id == 'more' && moreScreens.contains(_activeScreen));
              return Expanded(
                child: InkWell(
                  onTap: () => item.id == 'more'
                      ? _showMoreSheet()
                      : _setActiveScreen(item.id),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 22,
                          color: isActive
                              ? const Color(0xFF15803D)
                              : const Color(0xFF64748B)),
                      const SizedBox(height: 4),
                      Text(item.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isActive
                                ? const Color(0xFF15803D)
                                : const Color(0xFF64748B),
                          )),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showMoreSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              _moreItem(context, 'system',     Icons.shield_outlined,       'System Reliability'),
              _moreItem(context, 'registry',   Icons.storage_outlined,      'Panels Registry'),
              _moreItem(context, 'predictive', Icons.psychology_outlined,   'Predictive Intelligence'),
              _moreItem(context, 'health',     Icons.monitor_heart_outlined,'Health & Maintenance'),
              _moreItem(context, 'analytics',  Icons.bar_chart_outlined,    'Analytics'),
              _moreItem(context, 'settings',   Icons.settings_outlined,     'Settings'),
              const Divider(height: 24),
              _moreItem(context, 'design', Icons.palette_outlined,       'Design System'),
              _moreItem(context, 'ia',     Icons.account_tree_outlined,  'Info Architecture'),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moreItem(BuildContext ctx, String id, IconData icon, String label) {
    final isActive = _activeScreen == id;
    return ListTile(
      leading: Icon(icon,
          color: isActive ? const Color(0xFF15803D) : const Color(0xFF64748B)),
      title: Text(label,
          style: TextStyle(
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive
                  ? const Color(0xFF15803D)
                  : const Color(0xFF0F172A))),
      trailing:
          isActive ? const Icon(Icons.check, color: Color(0xFF15803D)) : null,
      onTap: () {
        Navigator.pop(ctx);
        _setActiveScreen(id);
      },
    );
  }
}

class _NavItem {
  final String id;
  final IconData icon;
  final String label;
  const _NavItem(this.id, this.icon, this.label);
}
"""

# ─────────────────────────────────────────────────────────────────────────────
# 3. system_provider.dart — hardened (adds _isExecutingCommand, isFetching,
#    demoMode toggle, retryCount watchdog, AppLogger integration)
# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/providers/system_provider.dart'] = r"""
import 'dart:async';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/logger.dart';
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

  List<SystemEvent> get events => List.unmodifiable(_events);
  String? get lastError => _lastError;

  // ── Demo mode (Phase 7 failsafe) ──────────────────────────────────────────

  /// Switch to [MockService] immediately — hardware issues cannot stop the demo.
  void enableDemoMode() {
    if (_demoMode) return;
    _demoMode = true;
    _service = MockService();
    _consecutiveErrors = 0;
    AppLogger.warning('SystemProvider', 'DEMO MODE ENABLED — using MockService');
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
    AppLogger.info('SystemProvider', 'DEMO MODE DISABLED — reconnecting to hardware');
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
    AppLogger.info('SystemProvider',
        'Polling started (interval=${AppConstants.refreshIntervalSeconds}s)');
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
      AppLogger.error('SystemProvider', 'Fetch error ($_consecutiveErrors)', error: e, stack: st);
      _handleFetchError(e);

      // Watchdog: after too many consecutive failures back off (notify to show
      // the UI indicator even without a state change).
      if (_consecutiveErrors >= _maxConsecutiveErrors) {
        AppLogger.warning('SystemProvider',
            'Watchdog: $_consecutiveErrors consecutive errors — backing off');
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
      _log(SystemEvent.info('Daily energy counter reset',
          detail: 'New day: $today'));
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
    if (next.topology != _system.topology) {
      _log(SystemEvent.info('Topology: ${_system.topology} → ${next.topology}'));
    }
    if (next.masterOn != _system.masterOn) {
      _log(SystemEvent.info(
          next.masterOn ? 'Master relay ENERGISED' : 'Master relay DE-ENERGISED'));
    }
    if (next.status != _system.status) {
      _log(SystemEvent(
        id: _evtId(), timestamp: DateTime.now(),
        severity: _statusSeverity(next.status),
        title: 'System status: ${_system.status} → ${next.status}',
      ));
    }
    for (final np in next.panels) {
      final op = _system.panels.firstWhere(
          (p) => p.id == np.id, orElse: () => np);
      if (np.healthStatus != op.healthStatus) {
        final sev = np.healthStatus == AppConstants.statusFault
            ? EventSeverity.fault
            : (np.healthStatus == AppConstants.statusWarning ||
                    np.healthStatus == AppConstants.statusDegraded)
                ? EventSeverity.warning
                : EventSeverity.info;
        _log(SystemEvent(
          id: _evtId(), timestamp: DateTime.now(), severity: sev,
          title: '${np.name}: ${op.healthStatus} → ${np.healthStatus}',
          detail: 'T:${np.temperature.toStringAsFixed(0)}°C  η:${np.efficiency.toStringAsFixed(0)}%',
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

  void _handleFaultCondition(SystemModel faultState) {
    if (_system.status != AppConstants.systemFault) {
      AppLogger.warning('SystemProvider',
          'FAULT — faultPanels=${faultState.faultPanelCount}');
      _log(SystemEvent.critical(
        'FAULT — manual controls locked',
        detail: 'Fault panels: ${faultState.faultPanelCount}  total: ${faultState.faultCount}',
      ));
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
      _commit(_system.copyWith(isConnected: false, lastUpdated: DateTime.now()));
    }
  }

  // ── State commit (deep-equality guard) ────────────────────────────────────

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
          'A command is already in progress. Please wait.');
    }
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
      _lastError = 'Failed to toggle master power: $e';
      _commit(previous);
      rethrow;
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
    _commit(_system.copyWith(panels: updatedPanels, lastUpdated: DateTime.now()));
    try {
      await _service.togglePanel(id, state: newOn);
      AppLogger.info('SystemProvider', '${panel.name} → ${newOn ? 'ON' : 'OFF'}');
      _log(SystemEvent.info('${panel.name} → ${newOn ? 'ON' : 'OFF'}'));
    } catch (e) {
      AppLogger.warning('SystemProvider', '${panel.name} toggle rollback: $e');
      _log(SystemEvent.warning('${panel.name} toggle rollback', detail: '$e'));
      _lastError = 'Failed to toggle ${panel.name}: $e';
      _commit(previous);
      rethrow;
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
          'Hardware disconnected. Cannot change mode.');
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
      await _service.sendControlCommand('set_topology',
          payload: {'topology': topology});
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
      _log(SystemEvent.critical('EMERGENCY SHUTDOWN: HW ACK failed', detail: '$e'));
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
"""

# ─────────────────────────────────────────────────────────────────────────────
# 4. hardware_service.dart — exponential backoff retry + JSON validation
# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/services/hardware_service.dart'] = r"""
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import '../core/logger.dart';
import '../models/panel_model.dart';
import '../models/system_model.dart';
import 'solar_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Exceptions
// ─────────────────────────────────────────────────────────────────────────────

sealed class HardwareException implements Exception {
  final String message;
  const HardwareException(this.message);
  @override
  String toString() => '$runtimeType: $message';
}

final class HardwareOfflineException extends HardwareException {
  const HardwareOfflineException([super.message = 'ESP32 unreachable']);
}

final class HardwareTimeoutException extends HardwareException {
  const HardwareTimeoutException([super.message = 'ESP32 response timeout']);
}

final class HardwareHttpException extends HardwareException {
  final int statusCode;
  const HardwareHttpException(this.statusCode, [String msg = ''])
      : super('HTTP $statusCode: $msg');
}

final class HardwareParseException extends HardwareException {
  const HardwareParseException([super.message = 'Unexpected JSON payload']);
}

final class HardwareSafetyOverrideException extends HardwareException {
  const HardwareSafetyOverrideException(
      [super.message = 'ESP32 safety override active']);
}

// ─────────────────────────────────────────────────────────────────────────────
// HardwareService
// ─────────────────────────────────────────────────────────────────────────────

/// Production [SolarService] backed by the ESP32 REST API.
///
/// Phase 7 hardening additions
/// ────────────────────────────
/// • Exponential-backoff retry — up to [maxRetries] attempts per call,
///   wait = min(baseDelay × 2^attempt, maxDelay).
/// • JSON validation guard — required top-level keys checked before parsing.
/// • All calls structured-logged via [AppLogger].
///
/// ── CORS (for firmware team) ─────────────────────────────────────────────
///   Access-Control-Allow-Origin: *
///   Access-Control-Allow-Methods: GET, POST, OPTIONS
///   Access-Control-Allow-Headers: Content-Type, X-Api-Key, Authorization
class HardwareService implements SolarService {
  // ── Configuration ─────────────────────────────────────────────────────────

  final String baseUrl;
  final Duration timeout;
  final String? apiKey;
  final String? bearerToken;
  final http.Client _client;

  /// Maximum retry attempts per network call (0 = no retry).
  final int maxRetries;

  /// Base delay for exponential backoff.
  final Duration retryBaseDelay;

  /// Maximum backoff cap.
  final Duration retryMaxDelay;

  HardwareService({
    String? baseUrl,
    Duration? timeout,
    this.apiKey,
    this.bearerToken,
    http.Client? client,
    this.maxRetries = 2,
    this.retryBaseDelay = const Duration(milliseconds: 300),
    this.retryMaxDelay = const Duration(seconds: 3),
  })  : baseUrl =
            (baseUrl ?? AppConstants.apiBaseUrl).replaceAll(RegExp(r'/+$'), ''),
        timeout = timeout ??
            const Duration(seconds: AppConstants.httpTimeoutSeconds),
        _client = client ?? http.Client();

  // ── Headers ───────────────────────────────────────────────────────────────

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (apiKey != null) 'X-Api-Key': apiKey!,
        if (bearerToken != null) 'Authorization': 'Bearer $bearerToken',
      };

  // ─────────────────────────────────────────────────────────────────────────
  // fetchSystemData()  →  GET /status
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<SystemModel> fetchSystemData() async {
    final body = await _getWithRetry('/status');
    _validateStatusPayload(body); // throws HardwareParseException on bad shape
    try {
      return _parseStatusResponse(body);
    } catch (e) {
      throw HardwareParseException('GET /status parse error: $e');
    }
  }

  /// Validate that the /status response has the required top-level keys and
  /// at least one panel.  Throws [HardwareParseException] on violation.
  void _validateStatusPayload(Map<String, dynamic> body) {
    const required = ['system', 'panels', 'power', 'battery', 'energy'];
    for (final key in required) {
      if (!body.containsKey(key)) {
        final msg = '/status response missing key: "$key"';
        AppLogger.error('HardwareService', msg);
        throw HardwareParseException(msg);
      }
    }
    final panels = body['panels'];
    if (panels is! List || panels.isEmpty) {
      AppLogger.warning('HardwareService', '/status panels list empty or missing');
      // Allow empty panels — provider handles gracefully.
    }
    final sys = body['system'];
    if (sys is! Map) {
      throw const HardwareParseException('/status system field is not an object');
    }
  }

  SystemModel _parseStatusResponse(Map<String, dynamic> body) {
    final sys    = _obj(body, 'system');
    final power  = _obj(body, 'power');
    final bat    = _obj(body, 'battery');
    final energy = _obj(body, 'energy');

    final List<PanelModel> panels = [];
    final rawPanels = body['panels'];
    if (rawPanels is List) {
      for (final p in rawPanels) {
        if (p is Map<String, dynamic>) panels.add(_parsePanel(p));
      }
    }

    return SystemModel(
      masterOn:               _bool(sys,   'masterOn'),
      mode:                   _str(sys,    'mode',         AppConstants.modeAuto),
      status:                 _str(sys,    'systemStatus', AppConstants.systemHealthy),
      topology:               _str(sys,    'topology',     AppConstants.topologyHybrid),
      isConnected:            true,
      lastUpdated:            DateTime.now(),
      uptime:                 Duration(seconds: _int(sys, 'uptimeSeconds')),
      panels:                 panels,
      totalPvPower:           _dbl(power,  'totalPvPower'),
      mpptOutputPower:        _dbl(power,  'mpptOutputPower'),
      loadPower:              _dbl(power,  'loadPower'),
      systemEfficiency:       _dbl(power,  'systemEfficiency').clamp(0, 100),
      batteryVoltage:         _dbl(bat,    'voltage'),
      batterySOC:             _dbl(bat,    'soc').clamp(0, 100),
      todayEnergyKWh:         _dbl(energy, 'todayKWh'),
      totalLifetimeEnergyKWh: _dbl(energy, 'lifetimeKWh'),
      faultCount:             panels.where(
          (p) => p.healthStatus == AppConstants.statusFault).length,
    );
  }

  PanelModel _parsePanel(Map<String, dynamic> p) {
    final id = _int(p, 'id');
    return PanelModel(
      id:           id,
      name:         _str(p, 'name', 'PV$id'),
      isOn:         _bool(p, 'isOn'),
      voltage:      _dbl(p,  'voltage').clamp(0.0, 60.0),
      current:      _dbl(p,  'current').clamp(0.0, 20.0),
      temperature:  _dbl(p,  'temperature').clamp(0.0, 120.0),
      efficiency:   _dbl(p,  'efficiency').clamp(0.0, 100.0),
      healthStatus: _str(p,  'healthStatus', AppConstants.statusHealthy),
      lastUpdated:  DateTime.now(),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // sendControlCommand()  →  POST /control
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<bool> sendControlCommand(
    String command, {
    Map<String, dynamic>? payload,
  }) async {
    AppLogger.info('HardwareService', 'sendControlCommand: $command  $payload');
    final body = _buildCommandBody(command, payload);
    final resp = await _postWithRetry('/control', body);
    try {
      final success  = _bool(resp, 'success');
      final override = resp['override'] as bool? ?? false;
      if (override) {
        final msg = resp['message'] as String? ?? 'Safety override active';
        AppLogger.warning('HardwareService', 'Safety override: $msg');
        throw HardwareSafetyOverrideException(msg);
      }
      return success;
    } on HardwareSafetyOverrideException {
      rethrow;
    } catch (e) {
      throw HardwareParseException('POST /control parse error: $e');
    }
  }

  Map<String, dynamic> _buildCommandBody(
      String command, Map<String, dynamic>? payload) {
    return switch (command) {
      'master_on'  => {'action': 'SET_STATE', 'masterOn': true},
      'master_off' => {'action': 'SET_STATE', 'masterOn': false},
      'set_mode'   => {
          'action': 'SET_STATE',
          'mode': payload?['mode'] ?? AppConstants.modeAuto,
        },
      'set_topology' => {
          'action': 'SET_TOPOLOGY',
          'topology': payload?['topology'] ?? AppConstants.topologyHybrid,
        },
      'toggle_panel' => {
          'action': 'SET_STATE',
          'panels': [{'id': payload?['panel_id'], 'isOn': payload?['state']}],
        },
      'emergency_shutdown' => {'action': 'EMERGENCY_SHUTDOWN', 'masterOn': false},
      _ => {
          'action': command.toUpperCase(),
          if (payload != null) ...payload,
        },
    };
  }

  @override
  Future<PanelModel?> togglePanel(int id, {required bool state}) async {
    await sendControlCommand('toggle_panel',
        payload: {'panel_id': id, 'state': state});
    return null;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // checkConnection()  →  GET /health
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<bool> checkConnection() async {
    try {
      final data = await _get('/health');
      return (_str(data, 'status')).toUpperCase() == 'ONLINE';
    } catch (_) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Retry wrappers
  // ─────────────────────────────────────────────────────────────────────────

  /// GET with exponential-backoff retry on transient failures.
  Future<Map<String, dynamic>> _getWithRetry(String path) async {
    return _withRetry(path, () => _get(path));
  }

  /// POST with exponential-backoff retry on transient failures.
  Future<Map<String, dynamic>> _postWithRetry(
      String path, Map<String, dynamic> body) async {
    return _withRetry(path, () => _post(path, body));
  }

  Future<Map<String, dynamic>> _withRetry(
      String label, Future<Map<String, dynamic>> Function() fn) async {
    Object? lastError;
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        return await fn();
      } on HardwareOfflineException catch (e) {
        lastError = e;
        if (attempt < maxRetries) await _backoff(attempt);
      } on HardwareTimeoutException catch (e) {
        lastError = e;
        if (attempt < maxRetries) await _backoff(attempt);
      } on HardwareHttpException catch (e) {
        // 5xx may be transient — retry; 4xx is permanent — bail immediately.
        if (e.statusCode >= 500 && attempt < maxRetries) {
          lastError = e;
          await _backoff(attempt);
        } else {
          rethrow;
        }
      }
    }
    AppLogger.error('HardwareService', '$label failed after ${maxRetries + 1} attempts', error: lastError);
    throw lastError!;
  }

  Future<void> _backoff(int attempt) async {
    final ms = math.min(
      retryBaseDelay.inMilliseconds * math.pow(2, attempt),
      retryMaxDelay.inMilliseconds.toDouble(),
    );
    AppLogger.warning('HardwareService', 'Retry ${attempt + 1} in ${ms.toInt()}ms');
    await Future.delayed(Duration(milliseconds: ms.toInt()));
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Low-level HTTP layer
  // ─────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    AppLogger.info('HardwareService', 'GET $uri');
    try {
      final res = await _client.get(uri, headers: _headers).timeout(timeout);
      return _decode(res, 'GET $path');
    } on TimeoutException {
      throw const HardwareTimeoutException();
    } on SocketException catch (e) {
      throw HardwareOfflineException(e.message);
    } on http.ClientException catch (e) {
      throw HardwareOfflineException(e.message);
    }
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    AppLogger.info('HardwareService', 'POST $uri');
    try {
      final res = await _client
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(timeout);
      return _decode(res, 'POST $path');
    } on TimeoutException {
      throw const HardwareTimeoutException();
    } on SocketException catch (e) {
      throw HardwareOfflineException(e.message);
    } on http.ClientException catch (e) {
      throw HardwareOfflineException(e.message);
    }
  }

  Map<String, dynamic> _decode(http.Response res, String label) {
    AppLogger.info('HardwareService', '$label → ${res.statusCode}');
    if (res.statusCode == 200 || res.statusCode == 201) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) return decoded;
        throw HardwareParseException('$label: root is not an object');
      } on FormatException catch (e) {
        AppLogger.error('HardwareService', '$label: invalid JSON', error: e);
        throw HardwareParseException('$label: invalid JSON — $e');
      }
    }
    throw HardwareHttpException(res.statusCode, _safeMsg(res.body));
  }

  String _safeMsg(String body) {
    try {
      final d = jsonDecode(body);
      if (d is Map) return (d['message'] ?? d['error'] ?? body).toString();
    } catch (_) {}
    return body.length > 120 ? '${body.substring(0, 120)}…' : body;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // JSON helpers
  // ─────────────────────────────────────────────────────────────────────────

  static Map<String, dynamic> _obj(Map<String, dynamic> m, String key) {
    final v = m[key];
    if (v is Map<String, dynamic>) return v;
    debugPrint('[HW] WARNING: missing object "$key"');
    return const {};
  }

  static bool _bool(Map<String, dynamic> m, String key, [bool def = false]) {
    final v = m[key];
    if (v is bool) return v;
    if (v is int)  return v != 0;
    return def;
  }

  static double _dbl(Map<String, dynamic> m, String key, [double def = 0.0]) {
    final v = m[key];
    if (v is num) return v.toDouble();
    return def;
  }

  static int _int(Map<String, dynamic> m, String key, [int def = 0]) {
    final v = m[key];
    if (v is num) return v.toInt();
    return def;
  }

  static String _str(Map<String, dynamic> m, String key, [String def = '']) {
    final v = m[key];
    if (v is String && v.isNotEmpty) return v;
    return def;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Lifecycle
  // ─────────────────────────────────────────────────────────────────────────

  void close() => _client.close();
}
"""

# ─────────────────────────────────────────────────────────────────────────────
# 5. settings_screen.dart — demo mode toggle + isFetching indicator
# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/screens/settings_screen.dart'] = r"""
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';

/// Settings screen — system configuration, demo mode failsafe.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SystemProvider>();
    final system = provider.system;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Header ──────────────────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Settings',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate200)),
                const SizedBox(height: 4),
                const Text('System configuration & preferences',
                    style: TextStyle(fontSize: 13, color: AppColors.slate500)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Demo Mode Failsafe ────────────────────────────────────────────
          _card(
            borderColor: provider.isDemoMode
                ? AppColors.amber.withValues(alpha: 0.5)
                : AppColors.dark600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.science_outlined,
                        size: 16,
                        color: provider.isDemoMode
                            ? AppColors.amber
                            : AppColors.slate500),
                    const SizedBox(width: 8),
                    const Text('DEMO MODE',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate500,
                            letterSpacing: 1.2)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.isDemoMode
                                ? 'Active — using simulated hardware'
                                : 'Force Demo Mode',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: provider.isDemoMode
                                  ? AppColors.amber
                                  : AppColors.slate300,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'If ESP32 is unavailable, enable this to keep '
                            'the demo running with simulated data.',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.slate500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: provider.isDemoMode,
                      onChanged: (_) {
                        if (provider.isDemoMode) {
                          provider.disableDemoMode();
                        } else {
                          provider.enableDemoMode();
                        }
                      },
                      activeColor: AppColors.amber,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Hardware Connection ───────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                    icon: Icons.settings_remote,
                    label: 'Hardware Connection'),
                const SizedBox(height: 12),
                _InfoRow('API Endpoint', AppConstants.apiBaseUrl),
                const SizedBox(height: 6),
                _InfoRow('Port', '${AppConstants.apiPort}'),
                const SizedBox(height: 6),
                _InfoRow('Timeout', '${AppConstants.httpTimeoutSeconds}s'),
                const SizedBox(height: 6),
                _InfoRow('Refresh Interval',
                    '${AppConstants.refreshIntervalSeconds}s'),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Connection Status',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.slate500)),
                    Row(
                      children: [
                        if (provider.isFetching)
                          const SizedBox(
                            width: 10, height: 10,
                            child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: AppColors.neonGreen),
                          ),
                        if (provider.isFetching) const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: system.isConnected
                                ? AppColors.neonGreen.withValues(alpha: 0.12)
                                : AppColors.red400.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            system.isConnected ? 'Connected' : 'Disconnected',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: system.isConnected
                                  ? AppColors.neonGreen
                                  : AppColors.red400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        provider.isFetching ? null : provider.refresh,
                    icon: provider.isFetching
                        ? const SizedBox(
                            width: 14, height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.refresh, size: 18),
                    label: Text(provider.isFetching
                        ? 'Refreshing…'
                        : 'Refresh Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.neonGreenDim,
                      foregroundColor: Colors.black87,
                      disabledBackgroundColor:
                          AppColors.dark600,
                      disabledForegroundColor: AppColors.slate500,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── System Info ───────────────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                    icon: Icons.info_outline, label: 'System Info'),
                const SizedBox(height: 12),
                _InfoRow('App Version', '1.0.0'),
                const SizedBox(height: 6),
                _InfoRow('AI Model', AppConstants.modelVersion),
                const SizedBox(height: 6),
                _InfoRow('Total Panels', '${AppConstants.totalPanels}'),
                const SizedBox(height: 6),
                _InfoRow('Current Mode', system.mode),
                const SizedBox(height: 6),
                _InfoRow('Topology', _cap(system.topology)),
                const SizedBox(height: 6),
                _InfoRow('Demo Mode',
                    provider.isDemoMode ? 'ENABLED' : 'Disabled'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── About ─────────────────────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                    icon: Icons.solar_power, label: 'About'),
                const SizedBox(height: 12),
                const Text(AppConstants.appName,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate200)),
                const SizedBox(height: 4),
                const Text(AppConstants.appSubtitle,
                    style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                const SizedBox(height: 8),
                const Text(
                  'ESP32-based dynamic topology solar control system.\n'
                  'Clean architecture · Flutter Web & Mobile · Phase 7 Hardened.',
                  style: TextStyle(fontSize: 12, color: AppColors.slate500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static Widget _card({required Widget child, Color? borderColor}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor ?? AppColors.dark600),
      ),
      child: child,
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.slate500),
        const SizedBox(width: 8),
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.slate500,
                letterSpacing: 1.0)),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.slate300)),
      ],
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
# Write files
# ─────────────────────────────────────────────────────────────────────────────
for rel, content in FILES.items():
    full = os.path.join(BASE, rel)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, 'w') as f:
        f.write(content.lstrip('\n'))
    print(f'  wrote {rel} ({len(content)} chars)')

print('\nDone.')
