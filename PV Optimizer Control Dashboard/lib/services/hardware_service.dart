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
  const HardwareSafetyOverrideException([
    super.message = 'ESP32 safety override active',
  ]);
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
  }) : baseUrl = (baseUrl ?? AppConstants.apiBaseUrl).replaceAll(
         RegExp(r'/+$'),
         '',
       ),
       timeout =
           timeout ?? const Duration(seconds: AppConstants.httpTimeoutSeconds),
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
      AppLogger.warning(
        'HardwareService',
        '/status panels list empty or missing',
      );
      // Allow empty panels — provider handles gracefully.
    }
    final sys = body['system'];
    if (sys is! Map) {
      throw const HardwareParseException(
        '/status system field is not an object',
      );
    }
  }

  SystemModel _parseStatusResponse(Map<String, dynamic> body) {
    final sys = _obj(body, 'system');
    final power = _obj(body, 'power');
    final bat = _obj(body, 'battery');
    final energy = _obj(body, 'energy');

    final List<PanelModel> panels = [];
    final rawPanels = body['panels'];
    if (rawPanels is List) {
      for (final p in rawPanels) {
        if (p is Map<String, dynamic>) panels.add(_parsePanel(p));
      }
    }

    return SystemModel(
      masterOn: _bool(sys, 'masterOn'),
      mode: _str(sys, 'mode', AppConstants.modeAuto),
      status: _str(sys, 'systemStatus', AppConstants.systemHealthy),
      topology: _str(sys, 'topology', AppConstants.topologyHybrid),
      isConnected: true,
      lastUpdated: DateTime.now(),
      uptime: Duration(seconds: _int(sys, 'uptimeSeconds')),
      panels: panels,
      totalPvPower: _dbl(power, 'totalPvPower'),
      mpptOutputPower: _dbl(power, 'mpptOutputPower'),
      loadPower: _dbl(power, 'loadPower'),
      systemEfficiency: _dbl(power, 'systemEfficiency').clamp(0, 100),
      batteryVoltage: _dbl(bat, 'voltage'),
      batterySOC: _dbl(bat, 'soc').clamp(0, 100),
      todayEnergyKWh: _dbl(energy, 'todayKWh'),
      totalLifetimeEnergyKWh: _dbl(energy, 'lifetimeKWh'),
      faultCount: panels
          .where((p) => p.healthStatus == AppConstants.statusFault)
          .length,
    );
  }

  PanelModel _parsePanel(Map<String, dynamic> p) {
    final id = _int(p, 'id');
    return PanelModel(
      id: id,
      name: _str(p, 'name', 'PV$id'),
      isOn: _bool(p, 'isOn'),
      voltage: _dbl(p, 'voltage').clamp(0.0, 60.0),
      current: _dbl(p, 'current').clamp(0.0, 20.0),
      temperature: _dbl(p, 'temperature').clamp(0.0, 120.0),
      efficiency: _dbl(p, 'efficiency').clamp(0.0, 100.0),
      healthStatus: _str(p, 'healthStatus', AppConstants.statusHealthy),
      operationalStatus: _str(
        p,
        'operationalStatus',
        _bool(p, 'isOn') ? AppConstants.panelActive : AppConstants.panelOff,
      ),
      lastUpdated: DateTime.now(),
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
      final success = _bool(resp, 'success');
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
    String command,
    Map<String, dynamic>? payload,
  ) {
    return switch (command) {
      'master_on' => {'action': 'SET_STATE', 'masterOn': true},
      'master_off' => {'action': 'SET_STATE', 'masterOn': false},
      'set_mode' => {
        'action': 'SET_STATE',
        'mode': payload?['mode'] ?? AppConstants.modeAuto,
      },
      'set_topology' => {
        'action': 'SET_TOPOLOGY',
        'topology': payload?['topology'] ?? AppConstants.topologyHybrid,
      },
      'toggle_panel' => {
        'action': 'SET_STATE',
        'panels': [
          {'id': payload?['panel_id'], 'isOn': payload?['state']},
        ],
      },
      'emergency_shutdown' => {
        'action': 'EMERGENCY_SHUTDOWN',
        'masterOn': false,
      },
      _ => {'action': command.toUpperCase(), if (payload != null) ...payload},
    };
  }

  @override
  Future<PanelModel?> togglePanel(int id, {required bool state}) async {
    await sendControlCommand(
      'toggle_panel',
      payload: {'panel_id': id, 'state': state},
    );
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
    String path,
    Map<String, dynamic> body,
  ) async {
    return _withRetry(path, () => _post(path, body));
  }

  Future<Map<String, dynamic>> _withRetry(
    String label,
    Future<Map<String, dynamic>> Function() fn,
  ) async {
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
    AppLogger.error(
      'HardwareService',
      '$label failed after ${maxRetries + 1} attempts',
      error: lastError,
    );
    throw lastError!;
  }

  Future<void> _backoff(int attempt) async {
    final ms = math.min(
      retryBaseDelay.inMilliseconds * math.pow(2, attempt),
      retryMaxDelay.inMilliseconds.toDouble(),
    );
    AppLogger.warning(
      'HardwareService',
      'Retry ${attempt + 1} in ${ms.toInt()}ms',
    );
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
    String path,
    Map<String, dynamic> body,
  ) async {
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
    if (v is int) return v != 0;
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
