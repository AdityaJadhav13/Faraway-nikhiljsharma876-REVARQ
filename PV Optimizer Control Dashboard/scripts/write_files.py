#!/usr/bin/env python3
"""Helper to write Dart source files for the Solar Intelligence refactor."""
import os

BASE = '/Users/adityajadhav/Downloads/solar_intelligence_flutter/lib'

# ─────────────────────────────────────────────────────────────────────────────
# solar_service.dart
# ─────────────────────────────────────────────────────────────────────────────
SOLAR_SERVICE = """\
import '../models/panel_model.dart';
import '../models/system_model.dart';

/// Canonical service abstraction for the Solar Intelligence Platform.
///
/// Both [MockService] (dev/demo) and the future [HttpHardwareService]
/// (ESP32 production) implement this interface.  The [SystemProvider] only
/// depends on [SolarService], so swapping data sources requires zero UI changes.
abstract class SolarService {
  /// Fetch the latest full system snapshot. Throws on unrecoverable error.
  Future<SystemModel> fetchSystemData();

  /// Send a generic control command.
  ///   [command] – e.g. 'master_on', 'set_mode', 'emergency_shutdown'
  ///   [payload] – optional arguments, e.g. {'panel_id': 2, 'state': false}
  /// Returns true if command was acknowledged.
  Future<bool> sendControlCommand(String command, {Map<String, dynamic>? payload});

  /// Ping the hardware controller. Returns true when reachable.
  Future<bool> checkConnection();

  /// Toggle a single panel relay by [id].
  /// Returns the updated [PanelModel], or null if the ID is unknown.
  Future<PanelModel?> togglePanel(int id, {required bool state});
}

/// Backwards-compatible alias — migrate to [SolarService] in new code.
typedef HardwareService = SolarService;
"""

# ─────────────────────────────────────────────────────────────────────────────
# mock_service.dart
# ─────────────────────────────────────────────────────────────────────────────
MOCK_SERVICE = """\
import 'dart:math';
import '../core/constants/app_constants.dart';
import '../models/panel_model.dart';
import '../models/system_model.dart';
import 'solar_service.dart';

/// Industrial-grade mock implementation of [SolarService].
///
/// Simulates realistic PV array behaviour for dev/demo environments.
/// Replace with [HttpHardwareService] for ESP32 production integration.
///
/// Simulation features:
///   • Voltage / current micro-fluctuations on every poll (±0.3 V / ±0.2 A)
///   • Temperature rise when ON, gradual cool-down when OFF
///   • Efficiency drift driven by temperature
///   • Low-probability fault injection (overheating, underperformance, comms loss)
///   • Battery SOC rises when producing, falls when load is high
///   • Energy accumulators (todayEnergyKWh, totalLifetimeEnergyKWh)
///   • AUTO mode prevents manual panel toggling (matches real-hardware semantics)
///   • Emergency shutdown turns all panels off instantly
class MockService implements SolarService {
  MockService() {
    _bootTime = DateTime.now();
    _lastEnergyTick = DateTime.now();
  }

  final _rng = Random();

  late DateTime _bootTime;
  late DateTime _lastEnergyTick;

  // ── Mutable internal state persists across poll cycles ───────────────────

  SystemModel _state = _buildInitialState();

  // ── SolarService contract ────────────────────────────────────────────────

  @override
  Future<SystemModel> fetchSystemData() async {
    await Future.delayed(const Duration(milliseconds: 280));
    _state = _tick(_state);
    return _state;
  }

  @override
  Future<bool> sendControlCommand(
    String command, {
    Map<String, dynamic>? payload,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));
    switch (command) {
      case 'master_on':
        _state = _state.copyWith(masterOn: true, lastUpdated: DateTime.now());
      case 'master_off':
        _state = _state.copyWith(masterOn: false, lastUpdated: DateTime.now());
      case 'emergency_shutdown':
        _state = _emergencyShutdown(_state);
      case 'set_mode':
        final mode = payload?['mode'] as String?;
        if (mode != null && AppConstants.systemModes.contains(mode)) {
          _state = _state.copyWith(mode: mode, lastUpdated: DateTime.now());
        }
    }
    return true;
  }

  @override
  Future<bool> checkConnection() async {
    await Future.delayed(const Duration(milliseconds: 80));
    return true;
  }

  @override
  Future<PanelModel?> togglePanel(int id, {required bool state}) async {
    await Future.delayed(const Duration(milliseconds: 150));

    // AUTO mode: hardware ignores manual toggle commands
    if (_state.mode == AppConstants.modeAuto) return null;

    final idx = _state.panels.indexWhere((p) => p.id == id);
    if (idx == -1) return null;

    final updated = _state.panels[idx].copyWith(
      isOn: state,
      lastUpdated: DateTime.now(),
    );
    final newPanels = List<PanelModel>.from(_state.panels)..[idx] = updated;
    _state = _state.copyWith(panels: newPanels, lastUpdated: DateTime.now());
    return updated;
  }

  // ── Main simulation tick (called on every fetchSystemData) ───────────────

  SystemModel _tick(SystemModel s) {
    final now = DateTime.now();
    final dtSeconds = now.difference(_lastEnergyTick).inMilliseconds / 1000.0;
    _lastEnergyTick = now;

    // 1. Apply fluctuations to each panel
    final updatedPanels = s.panels.map((p) => _fluctuatePanel(p)).toList();

    // 2. Re-derive aggregated power
    final totalW = updatedPanels.fold<double>(0, (sum, p) => sum + p.power);
    final totalKw = totalW / 1000.0;
    final mpptKw = totalKw * (0.94 + _rng.nextDouble() * 0.04); // 94–98% MPPT
    final loadKw = (0.6 + _rng.nextDouble() * 0.4).clamp(0.0, totalKw + 0.3);
    final sysEta = totalKw > 0 ? (mpptKw / totalKw * 100).clamp(0, 100) : 0.0;

    // 3. Battery SOC dynamics
    final netKw = mpptKw - loadKw; // positive → charging, negative → draining
    final socDelta = netKw * dtSeconds / 3600.0 / 5.0 * 100; // 5 kWh battery
    final newSOC = (s.batterySOC + socDelta).clamp(5.0, 100.0);

    // 4. Battery voltage (approximate linear model 44–54 V over SOC)
    final newBatV = 44.0 + (newSOC / 100.0) * 10.0;

    // 5. Energy accumulation
    final energyDeltaKwh = totalKw * dtSeconds / 3600.0;
    final newTodayKwh = s.todayEnergyKWh + energyDeltaKwh;
    final newLifetimeKwh = s.totalLifetimeEnergyKWh + energyDeltaKwh;

    // 6. Derive system status from panel health
    final anyFault = updatedPanels.any(
      (p) => p.healthStatus == AppConstants.statusFault,
    );
    final anyWarning = updatedPanels.any(
      (p) =>
          p.healthStatus == AppConstants.statusWarning ||
          p.healthStatus == AppConstants.statusDegraded,
    );
    final newStatus = anyFault
        ? AppConstants.systemFault
        : anyWarning
            ? AppConstants.systemWarning
            : AppConstants.systemHealthy;

    final faults = updatedPanels
        .where(
          (p) =>
              p.healthStatus == AppConstants.statusFault ||
              p.healthStatus == AppConstants.statusOffline,
        )
        .length;

    return s.copyWith(
      panels: updatedPanels,
      totalPvPower: double.parse(totalKw.toStringAsFixed(3)),
      mpptOutputPower: double.parse(mpptKw.toStringAsFixed(3)),
      loadPower: double.parse(loadKw.toStringAsFixed(3)),
      systemEfficiency: double.parse(sysEta.toStringAsFixed(1)),
      batterySOC: double.parse(newSOC.toStringAsFixed(1)),
      batteryVoltage: double.parse(newBatV.toStringAsFixed(2)),
      todayEnergyKWh: double.parse(newTodayKwh.toStringAsFixed(4)),
      totalLifetimeEnergyKWh: double.parse(newLifetimeKwh.toStringAsFixed(4)),
      faultCount: faults,
      status: newStatus,
      isConnected: true,
      uptime: now.difference(_bootTime),
      lastUpdated: now,
    );
  }

  // ── Per-panel simulation ─────────────────────────────────────────────────

  PanelModel _fluctuatePanel(PanelModel p) {
    if (!p.isOn) {
      // Gradual cool-down when panel is off
      final coolTemp = (p.temperature - 0.3).clamp(25.0, 80.0);
      return p.copyWith(
        voltage: 0,
        current: 0,
        temperature: coolTemp,
        lastUpdated: DateTime.now(),
      );
    }

    // ── Voltage / current micro-fluctuation ──────────────────────────────
    final vDelta = (_rng.nextDouble() - 0.5) * 0.6; // ±0.3 V
    final aDelta = (_rng.nextDouble() - 0.5) * 0.4; // ±0.2 A
    final newV = (p.voltage + vDelta).clamp(20.0, 45.0);
    final newA = (p.current + aDelta).clamp(0.5, 12.0);

    // ── Temperature: rise when ON ────────────────────────────────────────
    final tempRise = 0.1 + _rng.nextDouble() * 0.2;
    final newTemp = (p.temperature + tempRise).clamp(25.0, 85.0);

    // ── Efficiency: degrades with temperature above 25°C ─────────────────
    // Standard: ~0.4% per °C above 25°C
    final tempCoeff = 0.4;
    final tempDerating = (newTemp - 25.0) * tempCoeff;
    var newEta = (p.efficiency - tempDerating * 0.01 + _rng.nextDouble() * 0.2 - 0.1)
        .clamp(30.0, 100.0);

    // ── Fault injection (low probability) ────────────────────────────────
    var newHealth = p.healthStatus;
    final roll = _rng.nextDouble();

    if (newTemp > 80.0) {
      // Overheating — always triggers fault
      newHealth = AppConstants.statusFault;
      newEta = newEta * 0.5;
    } else if (roll < 0.005) {
      // 0.5% chance: degrade to WARNING each tick
      if (newHealth == AppConstants.statusHealthy) {
        newHealth = AppConstants.statusWarning;
      }
    } else if (roll < 0.002) {
      // 0.2% chance: short communication drop → DEGRADED
      newHealth = AppConstants.statusDegraded;
    } else if (roll > 0.997 && newHealth != AppConstants.statusHealthy) {
      // Natural recovery (0.3% chance per tick for non-healthy panels)
      newHealth = AppConstants.statusHealthy;
      newEta = (newEta + 5.0).clamp(0, 100);
    }

    // Underperformance check (< 50 W when should be producing ~400 W)
    final computedPower = newV * newA;
    if (computedPower < 50.0 && newHealth == AppConstants.statusHealthy) {
      newHealth = AppConstants.statusWarning;
    }

    return p.copyWith(
      voltage: double.parse(newV.toStringAsFixed(2)),
      current: double.parse(newA.toStringAsFixed(2)),
      temperature: double.parse(newTemp.toStringAsFixed(1)),
      efficiency: double.parse(newEta.toStringAsFixed(1)),
      healthStatus: newHealth,
      lastUpdated: DateTime.now(),
    );
  }

  // ── Emergency shutdown ───────────────────────────────────────────────────

  SystemModel _emergencyShutdown(SystemModel s) {
    final offPanels = s.panels
        .map((p) => p.copyWith(isOn: false, lastUpdated: DateTime.now()))
        .toList();
    return s.copyWith(
      masterOn: false,
      panels: offPanels,
      status: AppConstants.systemFault,
      lastUpdated: DateTime.now(),
    );
  }

  // ── Initial state — 4 PV panels ─────────────────────────────────────────

  static SystemModel _buildInitialState() {
    // Scalable design: add more entries here to support 8, 12, 16+ panels
    // without touching any other code.
    final panels = <PanelModel>[
      PanelModel(
        id: 0,
        name: 'PV1',
        isOn: true,
        voltage: 38.4,
        current: 9.2,
        temperature: 42.0,
        efficiency: 94.0,
        healthStatus: AppConstants.statusHealthy,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 1,
        name: 'PV2',
        isOn: true,
        voltage: 37.9,
        current: 8.8,
        temperature: 43.5,
        efficiency: 91.0,
        healthStatus: AppConstants.statusHealthy,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 2,
        name: 'PV3',
        isOn: true,
        voltage: 36.1,
        current: 7.9,
        temperature: 46.0,
        efficiency: 84.0,
        healthStatus: AppConstants.statusWarning,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 3,
        name: 'PV4',
        isOn: true,
        voltage: 38.7,
        current: 9.3,
        temperature: 41.0,
        efficiency: 96.0,
        healthStatus: AppConstants.statusHealthy,
        lastUpdated: DateTime.now(),
      ),
    ];

    final totalKw =
        panels.fold<double>(0, (s, p) => s + p.power) / 1000.0;

    return SystemModel(
      masterOn: true,
      mode: AppConstants.modeAuto,
      status: AppConstants.systemOptimizing,
      topology: AppConstants.topologyHybrid,
      panels: panels,
      isConnected: true,
      lastUpdated: DateTime.now(),
      totalPvPower: double.parse(totalKw.toStringAsFixed(3)),
      mpptOutputPower: double.parse((totalKw * 0.96).toStringAsFixed(3)),
      batteryVoltage: 48.3,
      batterySOC: 72.0,
      loadPower: 0.85,
      systemEfficiency: 96.0,
      todayEnergyKWh: 3.24,
      totalLifetimeEnergyKWh: 1847.5,
      faultCount: 0,
      uptime: Duration.zero,
    );
  }
}
"""

PANEL_MODEL = """\
import '../core/constants/app_constants.dart';

/// Represents a single solar panel's real-time state.
///
/// Immutable value object. Mutations return a new instance via copyWith().
/// JSON keys are snake_case for direct ESP32 compatibility.
///
/// [power] is always derived from [voltage] x [current] — never stored.
/// [efficiency] reflects operational health as a percentage of rated output.
class PanelModel {
  final int id;

  /// Human-readable label: PV1, PV2, PV3, PV4 ...
  final String name;

  /// Whether the panel relay is closed (producing power).
  final bool isOn;

  /// Operating voltage in Volts. Clamped >= 0.
  final double voltage;

  /// Output current in Amperes. Clamped >= 0.
  final double current;

  /// Panel surface temperature in degrees C.
  final double temperature;

  /// Operational efficiency as a percentage (0-100).
  final double efficiency;

  /// Health classification. One of AppConstants.status* constants.
  final String healthStatus;

  /// Timestamp of the most recent telemetry update.
  final DateTime lastUpdated;

  // Computed properties

  /// Instantaneous power output in Watts (always V x I).
  /// Returns 0 when the panel is off. Never stored — always derived.
  double get power => isOn ? (voltage * current).clamp(0, double.infinity) : 0.0;

  /// Rated peak power per panel in Watts (nominal 400 W class).
  static const double ratedPowerW = 400.0;

  /// Power output as a fraction of ratedPowerW (0.0-1.0).
  double get powerFraction => (power / ratedPowerW).clamp(0.0, 1.0);

  const PanelModel({
    required this.id,
    required this.name,
    required this.isOn,
    required this.voltage,
    required this.current,
    required this.temperature,
    required this.efficiency,
    required this.healthStatus,
    required this.lastUpdated,
  })  : assert(voltage >= 0, 'Voltage must not be negative'),
        assert(current >= 0, 'Current must not be negative'),
        assert(temperature >= 0, 'Temperature must not be negative'),
        assert(efficiency >= 0 && efficiency <= 100, 'Efficiency must be 0-100');

  factory PanelModel.fromJson(Map<String, dynamic> json) {
    final rawId = (json['id'] as num).toInt();
    final v = ((json['voltage'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 60.0);
    final a = ((json['current'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 20.0);
    return PanelModel(
      id: rawId,
      name: json['name'] as String? ?? 'PV\${rawId + 1}',
      isOn: json['is_on'] as bool? ?? true,
      voltage: v,
      current: a,
      temperature: ((json['temperature'] as num?)?.toDouble() ?? 25.0).clamp(0.0, 120.0),
      efficiency: ((json['efficiency'] as num?)?.toDouble() ?? 100.0).clamp(0.0, 100.0),
      healthStatus: json['health_status'] as String? ?? AppConstants.statusHealthy,
      lastUpdated: json['last_updated'] != null
          ? DateTime.tryParse(json['last_updated'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'is_on': isOn,
        'voltage': double.parse(voltage.toStringAsFixed(2)),
        'current': double.parse(current.toStringAsFixed(2)),
        'power': double.parse(power.toStringAsFixed(2)),
        'temperature': double.parse(temperature.toStringAsFixed(1)),
        'efficiency': double.parse(efficiency.toStringAsFixed(1)),
        'health_status': healthStatus,
        'last_updated': lastUpdated.toIso8601String(),
      };

  PanelModel copyWith({
    int? id,
    String? name,
    bool? isOn,
    double? voltage,
    double? current,
    double? temperature,
    double? efficiency,
    String? healthStatus,
    DateTime? lastUpdated,
  }) {
    return PanelModel(
      id: id ?? this.id,
      name: name ?? this.name,
      isOn: isOn ?? this.isOn,
      voltage: voltage ?? this.voltage,
      current: current ?? this.current,
      temperature: temperature ?? this.temperature,
      efficiency: efficiency ?? this.efficiency,
      healthStatus: healthStatus ?? this.healthStatus,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  String toString() =>
      'PanelModel(\$name | V:\${voltage.toStringAsFixed(1)} A:\${current.toStringAsFixed(1)} '
      'W:\${power.toStringAsFixed(0)} | T:\${temperature.toStringAsFixed(0)}C | '
      'efficiency:\${efficiency.toStringAsFixed(0)}% | \$healthStatus)';
}
"""

SYSTEM_MODEL = """\
import '../core/constants/app_constants.dart';
import 'panel_model.dart';

/// Top-level system state snapshot — mirrors the full ESP32 telemetry payload.
///
/// Immutable value object. All fields are final; update via copyWith().
class SystemModel {
  // System control state
  final bool masterOn;
  final String mode;
  final String status;
  final String topology;
  final bool isConnected;
  final DateTime lastUpdated;

  // Panel collection
  final List<PanelModel> panels;

  // Power summary
  final double totalPvPower;
  final double mpptOutputPower;
  final double batteryVoltage;
  final double batterySOC;
  final double loadPower;
  final double systemEfficiency;

  // Energy accumulators
  final double todayEnergyKWh;
  final double totalLifetimeEnergyKWh;

  // Diagnostics
  final int faultCount;
  final Duration uptime;

  const SystemModel({
    required this.masterOn,
    required this.mode,
    required this.status,
    required this.topology,
    required this.panels,
    required this.isConnected,
    required this.lastUpdated,
    required this.totalPvPower,
    required this.mpptOutputPower,
    required this.batteryVoltage,
    required this.batterySOC,
    required this.loadPower,
    required this.systemEfficiency,
    required this.todayEnergyKWh,
    required this.totalLifetimeEnergyKWh,
    required this.faultCount,
    required this.uptime,
  });

  factory SystemModel.initial() => SystemModel(
        masterOn: false,
        mode: AppConstants.modeAuto,
        status: AppConstants.systemHealthy,
        topology: AppConstants.topologyHybrid,
        panels: const [],
        isConnected: false,
        lastUpdated: DateTime.now(),
        totalPvPower: 0.0,
        mpptOutputPower: 0.0,
        batteryVoltage: 48.0,
        batterySOC: 0.0,
        loadPower: 0.0,
        systemEfficiency: 0.0,
        todayEnergyKWh: 0.0,
        totalLifetimeEnergyKWh: 0.0,
        faultCount: 0,
        uptime: Duration.zero,
      );

  factory SystemModel.fromJson(Map<String, dynamic> json) {
    return SystemModel(
      masterOn: json['master_on'] as bool? ?? false,
      mode: json['mode'] as String? ?? AppConstants.modeAuto,
      status: json['status'] as String? ?? AppConstants.systemHealthy,
      topology: json['topology'] as String? ?? AppConstants.topologyHybrid,
      panels: (json['panels'] as List<dynamic>? ?? [])
          .map((p) => PanelModel.fromJson(p as Map<String, dynamic>))
          .toList(),
      isConnected: json['is_connected'] as bool? ?? false,
      lastUpdated: json['last_updated'] != null
          ? DateTime.tryParse(json['last_updated'] as String) ?? DateTime.now()
          : DateTime.now(),
      totalPvPower: (json['total_pv_power'] as num?)?.toDouble() ?? 0.0,
      mpptOutputPower: (json['mppt_output_power'] as num?)?.toDouble() ?? 0.0,
      batteryVoltage: (json['battery_voltage'] as num?)?.toDouble() ?? 48.0,
      batterySOC: ((json['battery_soc'] as num?)?.toDouble() ?? 0.0).clamp(0, 100),
      loadPower: (json['load_power'] as num?)?.toDouble() ?? 0.0,
      systemEfficiency: ((json['system_efficiency'] as num?)?.toDouble() ?? 0.0).clamp(0, 100),
      todayEnergyKWh: (json['today_energy_kwh'] as num?)?.toDouble() ?? 0.0,
      totalLifetimeEnergyKWh: (json['total_lifetime_energy_kwh'] as num?)?.toDouble() ?? 0.0,
      faultCount: (json['fault_count'] as num?)?.toInt() ?? 0,
      uptime: Duration(seconds: (json['uptime_seconds'] as num?)?.toInt() ?? 0),
    );
  }

  Map<String, dynamic> toJson() => {
        'master_on': masterOn,
        'mode': mode,
        'status': status,
        'topology': topology,
        'panels': panels.map((p) => p.toJson()).toList(),
        'is_connected': isConnected,
        'last_updated': lastUpdated.toIso8601String(),
        'total_pv_power': totalPvPower,
        'mppt_output_power': mpptOutputPower,
        'battery_voltage': batteryVoltage,
        'battery_soc': batterySOC,
        'load_power': loadPower,
        'system_efficiency': systemEfficiency,
        'today_energy_kwh': todayEnergyKWh,
        'total_lifetime_energy_kwh': totalLifetimeEnergyKWh,
        'fault_count': faultCount,
        'uptime_seconds': uptime.inSeconds,
      };

  SystemModel copyWith({
    bool? masterOn,
    String? mode,
    String? status,
    String? topology,
    List<PanelModel>? panels,
    bool? isConnected,
    DateTime? lastUpdated,
    double? totalPvPower,
    double? mpptOutputPower,
    double? batteryVoltage,
    double? batterySOC,
    double? loadPower,
    double? systemEfficiency,
    double? todayEnergyKWh,
    double? totalLifetimeEnergyKWh,
    int? faultCount,
    Duration? uptime,
  }) {
    return SystemModel(
      masterOn: masterOn ?? this.masterOn,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      topology: topology ?? this.topology,
      panels: panels ?? this.panels,
      isConnected: isConnected ?? this.isConnected,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      totalPvPower: totalPvPower ?? this.totalPvPower,
      mpptOutputPower: mpptOutputPower ?? this.mpptOutputPower,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      batterySOC: batterySOC ?? this.batterySOC,
      loadPower: loadPower ?? this.loadPower,
      systemEfficiency: systemEfficiency ?? this.systemEfficiency,
      todayEnergyKWh: todayEnergyKWh ?? this.todayEnergyKWh,
      totalLifetimeEnergyKWh: totalLifetimeEnergyKWh ?? this.totalLifetimeEnergyKWh,
      faultCount: faultCount ?? this.faultCount,
      uptime: uptime ?? this.uptime,
    );
  }

  // Computed helpers

  int get activePanelCount =>
      panels.where((p) => p.isOn && p.healthStatus != AppConstants.statusOffline).length;

  int get healthyPanelCount =>
      panels.where((p) => p.healthStatus == AppConstants.statusHealthy).length;

  int get warningPanelCount =>
      panels.where((p) =>
          p.healthStatus == AppConstants.statusWarning ||
          p.healthStatus == AppConstants.statusDegraded).length;

  int get faultPanelCount =>
      panels.where((p) =>
          p.healthStatus == AppConstants.statusFault ||
          p.healthStatus == AppConstants.statusOffline).length;

  double calculateTotalPower() =>
      panels.fold<double>(0, (sum, p) => sum + p.power) / 1000.0;

  double calculateEfficiency() {
    final active = panels.where((p) => p.isOn).toList();
    if (active.isEmpty) return 0.0;
    return active.fold<double>(0, (s, p) => s + p.efficiency) / active.length;
  }

  @override
  String toString() =>
      'SystemModel(\${totalPvPower.toStringAsFixed(2)}kW | '
      'SOC:\${batterySOC.toStringAsFixed(0)}% | panels:\${panels.length} | \$status)';
}
"""

files = {
    'lib/models/panel_model.dart': PANEL_MODEL,
    'lib/models/system_model.dart': SYSTEM_MODEL,
    'lib/services/solar_service.dart': SOLAR_SERVICE,
    'lib/services/mock_service.dart': MOCK_SERVICE,
}

for path, content in files.items():
    full = os.path.join(BASE.replace('/lib', ''), path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, 'w') as f:
        f.write(content)
    print(f"  written: {path} ({len(content)} chars)")

print("All files written.")
