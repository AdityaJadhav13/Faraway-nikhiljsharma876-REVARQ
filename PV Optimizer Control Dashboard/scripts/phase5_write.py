#!/usr/bin/env python3
"""Phase 5 — write hardware_service.dart + patch app_constants.dart."""
import os, re

BASE = '/Users/adityajadhav/Downloads/solar_intelligence_flutter'

# ─────────────────────────────────────────────────────────────────────────────
# 1. hardware_service.dart
# ─────────────────────────────────────────────────────────────────────────────
HARDWARE_SERVICE = r"""
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/constants/app_constants.dart';
import '../models/panel_model.dart';
import '../models/system_model.dart';
import 'solar_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Exceptions
// ─────────────────────────────────────────────────────────────────────────────

/// Base class for all hardware communication failures.
/// [SystemProvider] catches these and routes them to _handleFetchError.
sealed class HardwareException implements Exception {
  final String message;
  const HardwareException(this.message);
  @override
  String toString() => '$runtimeType: $message';
}

/// Network unreachable: WiFi down, DNS failure, no route.
final class HardwareOfflineException extends HardwareException {
  const HardwareOfflineException([super.message = 'ESP32 unreachable']);
}

/// TCP/HTTP established but ESP32 took too long.
final class HardwareTimeoutException extends HardwareException {
  const HardwareTimeoutException([super.message = 'ESP32 response timeout']);
}

/// ESP32 returned HTTP 4xx / 5xx.
final class HardwareHttpException extends HardwareException {
  final int statusCode;
  const HardwareHttpException(this.statusCode, [String msg = ''])
      : super('HTTP $statusCode: $msg');
}

/// ESP32 returned malformed / unexpected JSON.
final class HardwareParseException extends HardwareException {
  const HardwareParseException([super.message = 'Unexpected JSON payload']);
}

/// ESP32 acknowledged the command but set override=true (safety block).
final class HardwareSafetyOverrideException extends HardwareException {
  const HardwareSafetyOverrideException(
      [super.message = 'ESP32 safety override active']);
}

// ─────────────────────────────────────────────────────────────────────────────
// HardwareService
// ─────────────────────────────────────────────────────────────────────────────

/// Production [SolarService] implementation backed by the ESP32 REST API.
///
/// ┌─────────────────────────────────────────────────────────────────────────┐
/// │  ESP32 REST API Contract  v1                                            │
/// │─────────────────────────────────────────────────────────────────────────│
/// │  GET  /status   → Full telemetry snapshot          (200 OK)            │
/// │  POST /control  → Issue control command             (200 OK)            │
/// │  GET  /health   → Ping / firmware version           (200 OK)            │
/// └─────────────────────────────────────────────────────────────────────────┘
///
/// ── CORS note for ESP32 firmware team ────────────────────────────────────
/// Flutter Web enforces same-origin restrictions. The ESP32 firmware MUST
/// respond with these headers on every response — including preflight OPTIONS:
///
///   Access-Control-Allow-Origin: *
///   Access-Control-Allow-Methods: GET, POST, OPTIONS
///   Access-Control-Allow-Headers: Content-Type, X-Api-Key, Authorization
///
/// If HTTPS is added later, replace '*' with the app's exact deployed origin.
///
/// ── Security — future-ready headers ─────────────────────────────────────
/// [_headers] already includes X-Api-Key / Bearer placeholders.
/// Activate by setting AppConstants.apiKey or passing bearerToken to the
/// constructor.  No structural changes to this class are required when the
/// firmware adds authentication.
///
/// ── Swap guide ───────────────────────────────────────────────────────────
/// In lib/providers/system_provider.dart constructor change ONE line:
///   _service = service ?? MockService()
/// to:
///   _service = service ?? HardwareService()
/// That is the only change needed to go live on real hardware.
class HardwareService implements SolarService {
  // ── Configuration ─────────────────────────────────────────────────────────

  final String baseUrl;
  final Duration timeout;

  /// Optional API key — sent as X-Api-Key header when set.
  final String? apiKey;

  /// Optional Bearer token — sent as Authorization header when set.
  final String? bearerToken;

  /// Shared HTTP client — reuses TCP keep-alive across repeated polls.
  final http.Client _client;

  HardwareService({
    String? baseUrl,
    Duration? timeout,
    this.apiKey,
    this.bearerToken,
    http.Client? client,
  })  : baseUrl = (baseUrl ?? AppConstants.apiBaseUrl).trimRight('/'),
        timeout = timeout ??
            const Duration(seconds: AppConstants.httpTimeoutSeconds),
        _client = client ?? http.Client();

  // ── Request headers ───────────────────────────────────────────────────────

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (apiKey != null) 'X-Api-Key': apiKey!,
        if (bearerToken != null) 'Authorization': 'Bearer $bearerToken',
      };

  // ─────────────────────────────────────────────────────────────────────────
  // fetchSystemData()  →  GET /status
  // ─────────────────────────────────────────────────────────────────────────

  /// Fetch the latest full system snapshot from the ESP32.
  ///
  /// Expected payload (all keys required; no nulls accepted from firmware):
  /// ```json
  /// {
  ///   "system": {
  ///     "masterOn": true, "mode": "MANUAL", "systemStatus": "HEALTHY",
  ///     "topology": "hybrid", "isConnected": true, "uptimeSeconds": 5320
  ///   },
  ///   "panels": [
  ///     { "id": 1, "isOn": true, "voltage": 18.7, "current": 4.2,
  ///       "temperature": 36.5, "efficiency": 94.1, "healthStatus": "HEALTHY" }
  ///   ],
  ///   "power": {
  ///     "totalPvPower": 312.4, "mpptOutputPower": 298.1,
  ///     "loadPower": 275.2,  "systemEfficiency": 94.3
  ///   },
  ///   "battery": { "voltage": 12.8, "soc": 82.5 },
  ///   "energy":  { "todayKWh": 3.42, "lifetimeKWh": 532.7 }
  /// }
  /// ```
  @override
  Future<SystemModel> fetchSystemData() async {
    final body = await _get('/status');
    try {
      return _parseStatusResponse(body);
    } catch (e) {
      throw HardwareParseException('GET /status parse error: $e');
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
      mode:                   _str(sys,    'mode',          AppConstants.modeAuto),
      status:                 _str(sys,    'systemStatus',  AppConstants.systemHealthy),
      topology:               _str(sys,    'topology',      AppConstants.topologyHybrid),
      isConnected:            true, // successful parse → hardware is reachable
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

  /// Send a control command to the ESP32.
  ///
  /// [command] values and their POST body:
  ///   'master_on'          → { "action":"SET_STATE", "masterOn":true }
  ///   'master_off'         → { "action":"SET_STATE", "masterOn":false }
  ///   'set_mode'           → { "action":"SET_STATE", "mode":"AUTO"|"MANUAL" }
  ///   'set_topology'       → { "action":"SET_TOPOLOGY", "topology":"..." }
  ///   'toggle_panel'       → { "action":"SET_STATE",
  ///                             "panels":[{"id":N,"isOn":bool}] }
  ///   'emergency_shutdown' → { "action":"EMERGENCY_SHUTDOWN","masterOn":false }
  ///
  /// Successful ACK:
  /// ```json
  /// { "success": true, "override": false, "message": "State updated" }
  /// ```
  /// Safety override (command blocked):
  /// ```json
  /// { "success": false, "override": true, "message": "Fault prevents action" }
  /// ```
  /// → throws [HardwareSafetyOverrideException]; provider reverts optimistic commit.
  @override
  Future<bool> sendControlCommand(
    String command, {
    Map<String, dynamic>? payload,
  }) async {
    final body = _buildCommandBody(command, payload);
    final resp = await _post('/control', body);
    try {
      final success  = _bool(resp, 'success');
      final override = resp['override'] as bool? ?? false;
      if (override) {
        final msg = resp['message'] as String? ?? 'Safety override active';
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
      'set_mode'       => {
          'action': 'SET_STATE',
          'mode': payload?['mode'] ?? AppConstants.modeAuto,
        },
      'set_topology'   => {
          'action': 'SET_TOPOLOGY',
          'topology': payload?['topology'] ?? AppConstants.topologyHybrid,
        },
      'toggle_panel'   => {
          'action': 'SET_STATE',
          'panels': [{'id': payload?['panel_id'], 'isOn': payload?['state']}],
        },
      'emergency_shutdown' => {
          'action': 'EMERGENCY_SHUTDOWN',
          'masterOn': false,
        },
      _ => {
          // Forward unknown commands with payload for future firmware extensibility.
          'action': command.toUpperCase(),
          if (payload != null) ...payload,
        },
    };
  }

  // ─────────────────────────────────────────────────────────────────────────
  // togglePanel()  →  POST /control  (SolarService convenience wrapper)
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Future<PanelModel?> togglePanel(int id, {required bool state}) async {
    await sendControlCommand('toggle_panel',
        payload: {'panel_id': id, 'state': state});
    // The provider's next scheduled poll will fetch the confirmed panel state.
    // Returning null is correct — do NOT synthesise a model from command args.
    return null;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // checkConnection()  →  GET /health
  // ─────────────────────────────────────────────────────────────────────────

  /// Ping the ESP32 /health endpoint.
  ///
  /// Expected response:
  /// ```json
  /// { "device": "ESP32-SOLAR", "status": "ONLINE", "firmwareVersion": "1.0.0" }
  /// ```
  /// Returns true only when status == "ONLINE".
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
  // Low-level HTTP layer
  // ─────────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    debugPrint('[HW] GET $uri');
    try {
      final res = await _client.get(uri, headers: _headers).timeout(timeout);
      return _decode(res, 'GET $path');
    } on TimeoutException {
      throw const HardwareTimeoutException();
    } on SocketException catch (e) {
      throw HardwareOfflineException(e.message);
    } on http.ClientException catch (e) {
      // Flutter Web wraps network errors in ClientException.
      throw HardwareOfflineException(e.message);
    }
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    debugPrint('[HW] POST $uri  $body');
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
    debugPrint('[HW] $label → ${res.statusCode}');
    if (res.statusCode == 200 || res.statusCode == 201) {
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) return decoded;
        throw HardwareParseException('$label: root is not an object');
      } on FormatException catch (e) {
        throw HardwareParseException('$label: invalid JSON — $e');
      }
    }
    throw HardwareHttpException(
        res.statusCode, _safeMsg(res.body));
  }

  String _safeMsg(String body) {
    try {
      final d = jsonDecode(body);
      if (d is Map) {
        return (d['message'] ?? d['error'] ?? body).toString();
      }
    } catch (_) {}
    return body.length > 120 ? '${body.substring(0, 120)}…' : body;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // JSON extraction helpers — never throws on missing / wrong-type keys
  // ─────────────────────────────────────────────────────────────────────────

  static Map<String, dynamic> _obj(Map<String, dynamic> m, String key) {
    final v = m[key];
    if (v is Map<String, dynamic>) return v;
    debugPrint('[HW] WARNING: missing/invalid object key "$key"');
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

  /// Close the shared HTTP client.
  /// Call from the owning provider's dispose() if using HardwareService.
  void close() => _client.close();
}
"""

# ─────────────────────────────────────────────────────────────────────────────
# 2. Patch app_constants.dart — add httpTimeoutSeconds + apiKey placeholder
# ─────────────────────────────────────────────────────────────────────────────
CONSTANTS_PATH = os.path.join(BASE, 'lib/core/constants/app_constants.dart')
constants_src = open(CONSTANTS_PATH).read()

# Add httpTimeoutSeconds = 3 and apiKey next to existing apiTimeoutSeconds.
OLD = "  static const int apiTimeoutSeconds = 10;"
NEW = """\
  static const int apiTimeoutSeconds = 10;
  /// Hard timeout for every HTTP request to the ESP32 (seconds).
  static const int httpTimeoutSeconds = 3;
  /// Optional API key sent as X-Api-Key header. Leave empty to disable.
  static const String apiKey = '';\
"""

if 'httpTimeoutSeconds' not in constants_src:
    constants_src = constants_src.replace(OLD, NEW, 1)
    open(CONSTANTS_PATH, 'w').write(constants_src)
    print('  patched app_constants.dart')
else:
    print('  app_constants.dart already has httpTimeoutSeconds — skipped')

# ─────────────────────────────────────────────────────────────────────────────
# 3. Write hardware_service.dart
# ─────────────────────────────────────────────────────────────────────────────
path = os.path.join(BASE, 'lib/services/hardware_service.dart')
with open(path, 'w') as f:
    f.write(HARDWARE_SERVICE.lstrip('\n'))
print(f'  wrote lib/services/hardware_service.dart ({len(HARDWARE_SERVICE)} chars)')

print('\nDone.')
