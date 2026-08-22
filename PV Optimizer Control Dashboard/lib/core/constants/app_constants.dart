/// App-wide constants for Solar Intelligence Platform.
/// No hardcoded strings in UI — use these instead.
class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────────────────────────
  static const String appName = 'Solar Intelligence';
  static const String appSubtitle = 'Dynamic Topology Control System';
  static const String modelVersion = 'v2.3.1';

  // ── API ───────────────────────────────────────────────────────────────────
  /// ESP32 base URL — update if device IP changes.
  static const String apiBaseUrl = 'http://10.229.167.85';
  static const int apiPort = 80;
  static const int apiTimeoutSeconds = 10;

  /// Hard timeout for every HTTP request to the ESP32 (seconds).
  /// ESP32 Arduino WebServer can be slow — give it 8s.
  static const int httpTimeoutSeconds = 8;

  /// Optional API key sent as X-Api-Key header. Leave empty to disable.
  static const String apiKey = '';

  // ── Polling ───────────────────────────────────────────────────────────────
  /// How often the provider fetches fresh data from hardware (seconds).
  /// 1s gives the dashboard a true SCADA-style live feel.
  static const int refreshIntervalSeconds = 1;

  /// Minimum milliseconds between consecutive fetches (debounce guard).
  static const int minFetchIntervalMs = 800;

  /// Seconds of silence before the provider marks the device as disconnected.
  static const int disconnectTimeoutSeconds = 8;

  /// Maximum event log entries kept in memory.
  static const int maxEventLogSize = 50;

  // ── System Modes ──────────────────────────────────────────────────────────
  static const String modeAuto = 'AUTO';
  static const String modeManual = 'MANUAL';
  static const List<String> systemModes = [modeAuto, modeManual];

  // ── Topology Modes ────────────────────────────────────────────────────────
  static const String topologySeries = 'series';
  static const String topologyParallel = 'parallel';
  static const String topologyHybrid = 'hybrid';
  static const String topologyBypass = 'bypass';
  static const List<String> topologyModes = [
    topologySeries,
    topologyParallel,
    topologyHybrid,
    topologyBypass,
  ];

  // ── Health Statuses ───────────────────────────────────────────────────────
  static const String statusHealthy = 'healthy';
  static const String statusWarning = 'warning';
  static const String statusFault = 'fault';
  static const String statusOffline = 'offline';
  static const String statusDegraded = 'degraded';
  static const String panelActive = 'ACTIVE';
  static const String panelShaded = 'SHADED';
  static const String panelBypassed = 'BYPASSED';
  static const String panelOff = 'OFF';
  static const String panelFault = 'FAULT';

  // ── History / Analytics ───────────────────────────────────────────────────
  static const int dashboardHistorySeconds = 60;

  // ── System Status Labels ──────────────────────────────────────────────────
  static const String systemHealthy = 'HEALTHY';
  static const String systemWarning = 'WARNING';
  static const String systemFault = 'FAULT';
  static const String systemOptimizing = 'OPTIMIZING';

  // ── UI Breakpoints ────────────────────────────────────────────────────────
  static const double mobileBreakpoint = 768.0;
  static const double desktopBreakpoint = 1024.0;

  // ── Panel Config ──────────────────────────────────────────────────────────
  static const int totalPanels = 6;
  static const double nominalVoltage = 38.0;
  static const double nominalCurrent = 9.0;

  // ── Solar Panel Hardware (INA219 + ESP32) ─────────────────────────────────
  /// Voltage threshold below which a panel is considered shaded.
  static const double shadedVoltageThreshold = 2.0;

  /// Rated peak power per small panel (≈12V × 0.1A = 1.2 W nominal).
  static const double panelRatedPowerW = 1.2;

  /// Maximum expected operating voltage per panel (fully-lit, no shading).
  static const double panelMaxVoltage = 10.0;

  // ── Route Names ───────────────────────────────────────────────────────────
  static const String routeSplash = '/';
  static const String routeHome = '/home';
}
