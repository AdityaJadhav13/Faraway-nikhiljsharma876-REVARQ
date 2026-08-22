import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import '../core/logger.dart';
import '../models/panel_model.dart';
import '../models/system_model.dart';
import 'solar_service.dart';

/// SolarService that talks to the ESP32 JSON API.
///
/// The ESP32 serves panel data as JSON at `GET /api`:
/// ```json
/// {"panels":[{"id":1,"voltage":4.56,"current":0.095,"status":"ACTIVE"}, ...]}
/// ```
///
/// When the ESP32 is unreachable the service automatically falls back to
/// **simulated data** — 6 solar panels with realistic voltage fluctuations
/// and auto topology optimization identical to the mock service.
/// The moment the real ESP32 becomes reachable, real data resumes seamlessly.
///
/// [isSimulated] is a public flag the UI reads to show "LIVE" vs "SIMULATED".
class EspHtmlService implements SolarService {
  final String baseUrl;
  final Duration timeout;

  /// True when the last data came from simulation, not the real ESP32.
  bool isSimulated = true;

  int _pollCount = 0;

  /// Check the ESP32 every N polls (≈ N seconds at 1 Hz polling).
  static const int _espCheckInterval = 3;

  /// After this many consecutive missed checks fall back to simulation.
  static const int _maxMissedChecks = 3;

  int _missedChecks = 0;

  /// Most recent successfully parsed real ESP32 data — served on every poll
  /// between background checks so the display is always stable.
  SystemModel? _lastRealData;

  /// Latest real data just returned by a background check, waiting to be
  /// picked up on the next [fetchSystemData] call.
  SystemModel? _pendingRealData;

  /// True while a background ESP32 connection attempt is in flight.
  bool _bgCheckInFlight = false;

  final http.Client _httpClient = http.Client();
  final _rng = Random();

  // ── Simulation state ──────────────────────────────────────────────────────
  // Hardware-realistic: 9–10 V operating range per panel
  final List<double> _simVoltages = [9.42, 9.18, 9.67, 9.33, 9.55, 9.21];
  final List<double> _simCurrents = [0.098, 0.096, 0.101, 0.099, 0.100, 0.097];
  final List<double> _simTemps = [32.0, 33.5, 31.0, 34.0, 32.5, 33.0];
  String _simMode = 'AUTO';

  // Demo shade cycling — rotate every 25 seconds
  int _shadedPanelIndex = -1;
  DateTime _lastShadeToggle = DateTime.now();
  static const int _shadeCycleSec = 25;

  EspHtmlService({String? baseUrl, Duration? timeout})
    : baseUrl = (baseUrl ?? AppConstants.apiBaseUrl).replaceAll(
        RegExp(r'/+$'),
        '',
      ),
      timeout = timeout ?? const Duration(seconds: 5);

  // ── HTTP fetch via package:http ───────────────────────────────────────────

  Future<String?> _tryFetchApi() async {
    final url = Uri.parse('$baseUrl/api');
    AppLogger.info('EspHtmlService', 'GET $url');
    try {
      final response = await _httpClient
          .get(
            url,
            headers: {'Accept': 'application/json', 'Connection': 'close'},
          )
          .timeout(timeout);

      AppLogger.info(
        'EspHtmlService',
        'Response ${response.statusCode}: ${response.body.length} bytes',
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        AppLogger.warning(
          'EspHtmlService',
          'HTTP ${response.statusCode}: ${response.body}',
        );
        return null;
      }
      final body = response.body.trim();
      if (body.isEmpty) {
        AppLogger.warning('EspHtmlService', 'Empty response body');
        return null;
      }
      return body;
    } on TimeoutException {
      AppLogger.warning(
        'EspHtmlService',
        'Request timed out after ${timeout.inSeconds}s',
      );
      return null;
    } on SocketException catch (e) {
      AppLogger.warning('EspHtmlService', 'Socket error: $e');
      return null;
    } on http.ClientException catch (e) {
      AppLogger.warning('EspHtmlService', 'HTTP client error: $e');
      return null;
    } catch (e) {
      AppLogger.warning('EspHtmlService', 'Unexpected fetch error: $e');
      return null;
    }
  }

  // ── Main entry point ──────────────────────────────────────────────────────

  /// Always returns **instantly** — never blocks on the network.
  ///
  ///   • ESP32 is checked every [_espCheckInterval] seconds in the background.
  ///   • While live: every poll returns the most-recent real data → smooth UI.
  ///   • After [_maxMissedChecks] consecutive failures → falls back to sim.
  ///   • When ESP32 comes back, live data resumes automatically.
  @override
  Future<SystemModel> fetchSystemData() async {
    _pollCount++;

    // 1. Fresh real data arrived from the last background check — adopt it.
    if (_pendingRealData != null) {
      _lastRealData = _pendingRealData;
      _pendingRealData = null;
      _missedChecks = 0;
      isSimulated = false;
      // Sync simulation voltages/currents so reconnect is seamless.
      for (
        var i = 0;
        i < _lastRealData!.panels.length && i < _simVoltages.length;
        i++
      ) {
        _simVoltages[i] = _lastRealData!.panels[i].voltage;
        _simCurrents[i] = _lastRealData!.panels[i].current > 0
            ? _lastRealData!.panels[i].current
            : _simCurrents[i];
        if (_lastRealData!.panels[i].temperature > 0) {
          _simTemps[i] = _lastRealData!.panels[i].temperature;
        }
      }
      _simMode = _lastRealData!.mode == AppConstants.modeManual
          ? 'MANUAL'
          : 'AUTO';
      AppLogger.info('EspHtmlService', '*** ESP32 LIVE — using real data ***');
      return _lastRealData!;
    }

    // 2. Fire a background check every _espCheckInterval polls (non-blocking).
    if (!_bgCheckInFlight && _pollCount % _espCheckInterval == 0) {
      _launchBackgroundCheck();
    }

    // 3. Within grace window — serve last real data, no sim flicker.
    if (_lastRealData != null && _missedChecks < _maxMissedChecks) {
      return _lastRealData!;
    }

    // 4. ESP32 unreachable too long — fall back to simulation.
    isSimulated = true;
    _lastRealData = null;
    return _simulatedData();
  }

  /// Fires an ESP32 HTTP request in the background (fire-and-forget).
  void _launchBackgroundCheck() {
    _bgCheckInFlight = true;
    _tryFetchApi()
        .then((body) {
          _bgCheckInFlight = false;
          if (body != null && body.isNotEmpty) {
            try {
              _pendingRealData = _parseJson(body);
              AppLogger.info(
                'EspHtmlService',
                'Background check: got real data',
              );
            } catch (e) {
              AppLogger.warning('EspHtmlService', 'Parse error: $e');
              _missedChecks++;
            }
          } else {
            _missedChecks++;
            AppLogger.info(
              'EspHtmlService',
              'ESP32 unreachable (missed=$_missedChecks)',
            );
          }
        })
        .catchError((Object e) {
          _bgCheckInFlight = false;
          _missedChecks++;
          AppLogger.warning('EspHtmlService', 'Background check error: $e');
        });
  }

  // ── JSON parser ───────────────────────────────────────────────────────────

  /// Parse JSON from ESP32 `/api` endpoint.
  ///
  /// Expected format (minimal):
  /// ```json
  /// {"panels":[{"id":1,"voltage":9.42,"current":0.098,"status":"ACTIVE"},...]}
  /// ```
  /// All fields except `id` and `voltage` are optional — reasonable defaults
  /// are applied so the dashboard always shows complete data.
  SystemModel _parseJson(String body) {
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Invalid JSON: $e — body: $body');
    }

    // ── Mode ──────────────────────────────────────────────────────────────
    final modeRaw = (json['mode'] as String? ?? 'AUTO').toUpperCase();
    final mode = modeRaw == 'MANUAL'
        ? AppConstants.modeManual
        : AppConstants.modeAuto;

    // ── Panels (primary data from ESP32) ──────────────────────────────────
    final panelList = json['panels'] as List<dynamic>? ?? [];
    final List<PanelModel> rawPanels = [];

    for (final pJson in panelList) {
      final p = pJson as Map<String, dynamic>;
      final id = (p['id'] as num?)?.toInt() ?? 0;
      if (id == 0) continue;

      final voltage = (p['voltage'] as num?)?.toDouble() ?? 0.0;
      final currentRaw = (p['current'] as num?)?.toDouble() ?? 0.0;
      // If ESP32 doesn't send current (INA219 not wired / not in firmware),
      // derive it proportionally from voltage: I = (V / 10.0) × 0.10 A
      // This matches the panel spec (100 mA at 10 V full sun).
      final current = (currentRaw > 0)
          ? currentRaw
          : (voltage / AppConstants.panelMaxVoltage) * 0.10;

      // Temperature: use ESP32 value if > 0, else carry forward sim temp.
      final tempEsp = (p['temperature'] as num?)?.toDouble() ?? 0.0;
      final temperature = tempEsp > 0
          ? tempEsp
          : (id <= _simTemps.length
                ? _simTemps[id - 1]
                : 30.0 + _rng.nextDouble() * 8.0);

      AppLogger.info(
        'EspHtmlService',
        'Panel $id: ${voltage}V  ${(current * 1000).toStringAsFixed(1)}mA',
      );

      rawPanels.add(
        PanelModel(
          id: id,
          name: 'PV$id',
          isOn: true, // Will be updated by topology assignment below
          voltage: voltage,
          current: current,
          temperature: double.parse(temperature.toStringAsFixed(1)),
          efficiency: (voltage / AppConstants.panelMaxVoltage * 100).clamp(
            0.0,
            100.0,
          ),
          healthStatus: AppConstants.statusHealthy, // Updated below
          operationalStatus: AppConstants.panelActive, // Updated below
          lastUpdated: DateTime.now(),
        ),
      );
    }

    if (rawPanels.isEmpty) {
      AppLogger.warning('EspHtmlService', 'JSON contained 0 panels: $body');
    }

    // ── Topology: use ESP32 value or infer from shade count ───────────────
    final shadedCount = rawPanels
        .where((p) => p.voltage < AppConstants.shadedVoltageThreshold)
        .length;

    String topology;
    final topologyRaw = (json['topology'] as String? ?? '').toLowerCase();
    if (AppConstants.topologyModes.contains(topologyRaw)) {
      topology = topologyRaw;
    } else {
      // Infer topology from shade count (hardware optimization rules)
      topology = _inferTopology(shadedCount);
      AppLogger.info(
        'EspHtmlService',
        'Topology not in JSON — inferred "$topology" from $shadedCount shaded panels',
      );
    }

    // ── Apply ACTIVE / SHADED / BYPASSED status based on topology ─────────
    final panels = _applyTopologyStatus(rawPanels, topology);

    // ── Relays: use ESP32 value or derive from panel isOn states ──────────
    List<bool> relays;
    final relayRaw = json['relays'] as List<dynamic>?;
    if (relayRaw != null && relayRaw.isNotEmpty) {
      relays = relayRaw
          .map(
            (v) =>
                v == true ||
                v == 1 ||
                v == '1' ||
                v.toString().toLowerCase() == 'true',
          )
          .toList();
    } else {
      relays = panels.map((p) => p.isOn).toList();
    }

    // ── Switch / control metadata ─────────────────────────────────────────
    final switchState = (json['switch_state'] as String? ?? 'stable')
        .toLowerCase();
    final controlSource = (json['control_source'] as String? ?? 'auto')
        .toLowerCase();
    DateTime? lastSwitchTs;
    if (json['last_switch_ts'] != null) {
      final rawTs = json['last_switch_ts'].toString().trim();
      lastSwitchTs = DateTime.tryParse(rawTs);
      if (lastSwitchTs == null) {
        final epoch = int.tryParse(rawTs);
        if (epoch != null) {
          final ms = epoch > 1000000000000 ? epoch : epoch * 1000;
          lastSwitchTs = DateTime.fromMillisecondsSinceEpoch(ms);
        }
      }
    }

    // ── Power (W, sum of voltage × current per active panel) ───────────────
    final activePanels = panels
        .where(
          (p) =>
              p.operationalStatus == AppConstants.panelActive ||
              p.operationalStatus == AppConstants.panelShaded,
        )
        .toList();
    final totalW = activePanels.fold<double>(
      0.0,
      (sum, p) => sum + p.voltage * p.current,
    );

    // ── System status ─────────────────────────────────────────────────────
    final anyFault = panels.any(
      (p) => p.healthStatus == AppConstants.statusFault,
    );
    final anyWarning = panels.any(
      (p) => p.healthStatus == AppConstants.statusWarning,
    );
    final systemStatus = anyFault
        ? AppConstants.systemFault
        : anyWarning
        ? AppConstants.systemWarning
        : AppConstants.systemHealthy;

    // Sync simulation state for seamless fallback
    for (var i = 0; i < panels.length && i < _simVoltages.length; i++) {
      _simVoltages[i] = panels[i].voltage;
      if (panels[i].current > 0) _simCurrents[i] = panels[i].current;
      if (panels[i].temperature > 0) _simTemps[i] = panels[i].temperature;
    }
    _simMode = modeRaw;

    return SystemModel(
      masterOn: activePanels.isNotEmpty,
      mode: mode,
      status: systemStatus,
      topology: topology,
      switchState: switchState,
      controlSource: controlSource,
      relays: relays,
      lastSwitchTs: lastSwitchTs,
      isConnected: true,
      lastUpdated: DateTime.now(),
      uptime: Duration.zero,
      panels: panels,
      totalPvPower: double.parse(totalW.toStringAsFixed(2)),
      mpptOutputPower: double.parse((totalW * 0.96).toStringAsFixed(2)),
      loadPower: 0.0,
      systemEfficiency: panels.isEmpty
          ? 0.0
          : activePanels.length / panels.length * 100.0,
      batteryVoltage: (json['battery_voltage'] as num?)?.toDouble() ?? 0.0,
      batterySOC: (json['battery_soc'] as num?)?.toDouble() ?? 0.0,
      todayEnergyKWh: (json['today_energy_kwh'] as num?)?.toDouble() ?? 0.0,
      totalLifetimeEnergyKWh:
          (json['lifetime_energy_kwh'] as num?)?.toDouble() ?? 0.0,
      faultCount: panels
          .where((p) => p.healthStatus == AppConstants.statusFault)
          .length,
    );
  }

  // ── Topology helpers ──────────────────────────────────────────────────────

  /// Infer topology from shaded panel count (hardware optimization rules):
  ///   0 shaded → 3S2P (hybrid)
  ///   1 shaded → BYPASS
  ///   2 shaded → PARALLEL
  ///   3+ shaded → 3S2P (hybrid)
  String _inferTopology(int shadedCount) {
    switch (shadedCount) {
      case 0:
        return AppConstants.topologyHybrid;
      case 1:
        return AppConstants.topologyBypass;
      case 2:
        return AppConstants.topologyParallel;
      default:
        return AppConstants.topologyHybrid;
    }
  }

  /// Assigns ACTIVE / SHADED / BYPASSED operationalStatus based on topology.
  List<PanelModel> _applyTopologyStatus(
    List<PanelModel> panels,
    String topology,
  ) {
    return panels.map((p) {
      final isLowVoltage = p.voltage < AppConstants.shadedVoltageThreshold;

      if (!isLowVoltage) {
        return p.copyWith(
          operationalStatus: AppConstants.panelActive,
          healthStatus: AppConstants.statusHealthy,
          isOn: true,
        );
      }

      // Panel is shaded (low voltage)
      if (topology == AppConstants.topologyBypass) {
        return p.copyWith(
          operationalStatus: AppConstants.panelBypassed,
          healthStatus: AppConstants.statusOffline,
          isOn: false,
        );
      }

      // PARALLEL or 3S2P — shaded panel stays in circuit, marked SHADED
      return p.copyWith(
        operationalStatus: AppConstants.panelShaded,
        healthStatus: AppConstants.statusWarning,
        isOn: true,
      );
    }).toList();
  }

  // ── Simulated ESP32 data ──────────────────────────────────────────────────

  /// Generates realistic 6-panel solar data that mimics what the real ESP32
  /// would return. Includes topology optimization and shade cycling.
  SystemModel _simulatedData() {
    final now = DateTime.now();

    // Demo shade cycling
    if (now.difference(_lastShadeToggle).inSeconds >= _shadeCycleSec) {
      _lastShadeToggle = now;
      if (_shadedPanelIndex == -1) {
        _shadedPanelIndex = _rng.nextInt(_simVoltages.length);
      } else {
        _shadedPanelIndex = -1;
      }
    }

    // Fluctuate panel values
    for (var i = 0; i < _simVoltages.length; i++) {
      if (i == _shadedPanelIndex) {
        _simVoltages[i] = (0.1 + _rng.nextDouble() * 0.8).clamp(0.0, 1.5);
        _simCurrents[i] = (0.005 + _rng.nextDouble() * 0.01).clamp(0.0, 0.05);
        _simTemps[i] = (_simTemps[i] + 0.05).clamp(25.0, 85.0);
      } else {
        _simVoltages[i] = (_simVoltages[i] + (_rng.nextDouble() - 0.5) * 0.4)
            .clamp(7.0, 10.5);
        _simCurrents[i] = (_simCurrents[i] + (_rng.nextDouble() - 0.5) * 0.01)
            .clamp(0.08, 0.12);
        _simTemps[i] = (_simTemps[i] + 0.05 + _rng.nextDouble() * 0.1).clamp(
          25.0,
          70.0,
        );
      }
    }

    // Build raw panels
    final rawPanels = List<PanelModel>.generate(_simVoltages.length, (i) {
      final v = double.parse(_simVoltages[i].toStringAsFixed(2));
      final a = double.parse(_simCurrents[i].toStringAsFixed(3));
      final t = double.parse(_simTemps[i].toStringAsFixed(1));
      final eff = (v / AppConstants.panelMaxVoltage * 100).clamp(0.0, 100.0);
      return PanelModel(
        id: i + 1,
        name: 'PV${i + 1}',
        isOn: true,
        voltage: v,
        current: a,
        temperature: t,
        efficiency: double.parse(eff.toStringAsFixed(1)),
        healthStatus: AppConstants.statusHealthy,
        operationalStatus: AppConstants.panelActive,
        lastUpdated: now,
      );
    });

    // Infer topology from shaded count and apply status
    final shadedCount = rawPanels
        .where((p) => p.voltage < AppConstants.shadedVoltageThreshold)
        .length;
    final topology = _inferTopology(shadedCount);
    final panels = _applyTopologyStatus(rawPanels, topology);

    final activePanels = panels
        .where(
          (p) =>
              p.operationalStatus == AppConstants.panelActive ||
              p.operationalStatus == AppConstants.panelShaded,
        )
        .toList();
    final totalW = activePanels.fold<double>(
      0,
      (s, p) => s + p.voltage * p.current,
    );
    final mpptW = totalW * (0.94 + _rng.nextDouble() * 0.04);

    final mode = _simMode == 'MANUAL'
        ? AppConstants.modeManual
        : AppConstants.modeAuto;

    final anyWarning = panels.any(
      (p) => p.healthStatus == AppConstants.statusWarning,
    );
    final status = anyWarning
        ? AppConstants.systemWarning
        : AppConstants.systemHealthy;

    return SystemModel(
      masterOn: activePanels.isNotEmpty,
      mode: mode,
      status: status,
      topology: topology,
      switchState: 'stable',
      controlSource: 'simulated',
      relays: panels.map((p) => p.isOn).toList(),
      lastSwitchTs: null,
      isConnected: true,
      lastUpdated: now,
      uptime: Duration.zero,
      panels: panels,
      totalPvPower: double.parse(totalW.toStringAsFixed(2)),
      mpptOutputPower: double.parse(mpptW.toStringAsFixed(2)),
      loadPower: 0.0,
      systemEfficiency: panels.isEmpty
          ? 0.0
          : activePanels.length / panels.length * 100.0,
      batteryVoltage: 0.0,
      batterySOC: 0.0,
      todayEnergyKWh: 0.0,
      totalLifetimeEnergyKWh: 0.0,
      faultCount: 0,
    );
  }

  // ── Control ───────────────────────────────────────────────────────────────

  @override
  Future<bool> sendControlCommand(
    String command, {
    Map<String, dynamic>? payload,
  }) async {
    if (isSimulated) {
      switch (command) {
        case 'toggle_panel':
          final id = payload?['panel_id'] as int? ?? 0;
          if (id >= 1 && id <= _simVoltages.length) {
            // Toggle by adjusting voltage to simulate shade/recovery
          }
        case 'set_mode':
          _simMode = _simMode == 'MANUAL' ? 'AUTO' : 'MANUAL';
        case 'master_on':
          for (var i = 0; i < _simVoltages.length; i++) {
            _simVoltages[i] = 9.0 + _rng.nextDouble();
          }
        case 'master_off':
        case 'emergency_shutdown':
          for (var i = 0; i < _simVoltages.length; i++) {
            _simVoltages[i] = 0.0;
          }
      }
      return true;
    }
    throw Exception(
      'ESP32 firmware does not support remote control. '
      'Only voltage monitoring is available via /api.',
    );
  }

  @override
  Future<PanelModel?> togglePanel(int id, {required bool state}) async {
    if (isSimulated) return null;
    throw Exception('ESP32 firmware does not support panel toggle.');
  }

  @override
  Future<bool> checkConnection() async {
    if (isSimulated) return true;
    try {
      return await _tryFetchApi() != null;
    } catch (_) {
      return false;
    }
  }

  void close() => _httpClient.close();
}
