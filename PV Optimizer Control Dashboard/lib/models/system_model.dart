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
  final String switchState;
  final String controlSource;
  final List<bool> relays;
  final DateTime? lastSwitchTs;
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

  static DateTime? _parseFlexibleTimestamp(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;

    final epoch = int.tryParse(raw);
    if (epoch == null) return null;
    // Handle either epoch seconds or milliseconds
    final ms = epoch > 1000000000000 ? epoch : epoch * 1000;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  const SystemModel({
    required this.masterOn,
    required this.mode,
    required this.status,
    required this.topology,
    this.switchState = 'stable',
    this.controlSource = 'auto',
    this.relays = const [],
    this.lastSwitchTs,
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
      switchState: json['switch_state'] as String? ?? 'stable',
      controlSource: json['control_source'] as String? ?? 'auto',
      relays: (json['relays'] as List<dynamic>? ?? [])
          .map((r) => r == true || r == 1 || r == '1' || r == 'true')
          .toList(),
      lastSwitchTs: _parseFlexibleTimestamp(json['last_switch_ts']),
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
      batterySOC: ((json['battery_soc'] as num?)?.toDouble() ?? 0.0).clamp(
        0,
        100,
      ),
      loadPower: (json['load_power'] as num?)?.toDouble() ?? 0.0,
      systemEfficiency: ((json['system_efficiency'] as num?)?.toDouble() ?? 0.0)
          .clamp(0, 100),
      todayEnergyKWh: (json['today_energy_kwh'] as num?)?.toDouble() ?? 0.0,
      totalLifetimeEnergyKWh:
          (json['total_lifetime_energy_kwh'] as num?)?.toDouble() ?? 0.0,
      faultCount: (json['fault_count'] as num?)?.toInt() ?? 0,
      uptime: Duration(seconds: (json['uptime_seconds'] as num?)?.toInt() ?? 0),
    );
  }

  Map<String, dynamic> toJson() => {
    'master_on': masterOn,
    'mode': mode,
    'status': status,
    'topology': topology,
    'switch_state': switchState,
    'control_source': controlSource,
    'relays': relays,
    'last_switch_ts': lastSwitchTs?.toIso8601String(),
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
    String? switchState,
    String? controlSource,
    List<bool>? relays,
    DateTime? lastSwitchTs,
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
      switchState: switchState ?? this.switchState,
      controlSource: controlSource ?? this.controlSource,
      relays: relays ?? this.relays,
      lastSwitchTs: lastSwitchTs ?? this.lastSwitchTs,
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
      totalLifetimeEnergyKWh:
          totalLifetimeEnergyKWh ?? this.totalLifetimeEnergyKWh,
      faultCount: faultCount ?? this.faultCount,
      uptime: uptime ?? this.uptime,
    );
  }

  // Computed helpers

  int get activePanelCount => panels
      .where((p) => p.isOn && p.healthStatus != AppConstants.statusOffline)
      .length;

  int get healthyPanelCount =>
      panels.where((p) => p.healthStatus == AppConstants.statusHealthy).length;

  int get warningPanelCount => panels
      .where(
        (p) =>
            p.healthStatus == AppConstants.statusWarning ||
            p.healthStatus == AppConstants.statusDegraded,
      )
      .length;

  int get faultPanelCount => panels
      .where(
        (p) =>
            p.healthStatus == AppConstants.statusFault ||
            p.healthStatus == AppConstants.statusOffline,
      )
      .length;

  double calculateTotalPower() =>
      panels.fold<double>(0, (sum, p) => sum + p.power) / 1000.0;

  double calculateEfficiency() {
    final active = panels.where((p) => p.isOn).toList();
    if (active.isEmpty) return 0.0;
    return active.fold<double>(0, (s, p) => s + p.efficiency) / active.length;
  }

  @override
  String toString() =>
      'SystemModel(${totalPvPower.toStringAsFixed(2)}W | '
      'SOC:${batterySOC.toStringAsFixed(0)}% | panels:${panels.length} | $status)';
}
