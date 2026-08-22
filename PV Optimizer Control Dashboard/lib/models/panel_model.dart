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

  /// Raw operational state from the controller.
  final String operationalStatus;

  /// Timestamp of the most recent telemetry update.
  final DateTime lastUpdated;

  // Computed properties

  /// Instantaneous power output in Watts (always V x I).
  /// Returns 0 when the panel is off. Never stored — always derived.
  double get power =>
      isOn ? (voltage * current).clamp(0, double.infinity) : 0.0;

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
    this.operationalStatus = AppConstants.panelActive,
    required this.lastUpdated,
  }) : assert(voltage >= 0, 'Voltage must not be negative'),
       assert(current >= 0, 'Current must not be negative'),
       assert(temperature >= 0, 'Temperature must not be negative'),
       assert(efficiency >= 0 && efficiency <= 100, 'Efficiency must be 0-100');

  factory PanelModel.fromJson(Map<String, dynamic> json) {
    final rawId = (json['id'] as num).toInt();
    final v = ((json['voltage'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 60.0);
    final a = ((json['current'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 20.0);
    return PanelModel(
      id: rawId,
      name: json['name'] as String? ?? 'PV${rawId + 1}',
      isOn: json['is_on'] as bool? ?? true,
      voltage: v,
      current: a,
      temperature: ((json['temperature'] as num?)?.toDouble() ?? 25.0).clamp(
        0.0,
        120.0,
      ),
      efficiency: ((json['efficiency'] as num?)?.toDouble() ?? 100.0).clamp(
        0.0,
        100.0,
      ),
      healthStatus:
          json['health_status'] as String? ?? AppConstants.statusHealthy,
      operationalStatus:
          json['operational_status'] as String? ?? AppConstants.panelActive,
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
    'operational_status': operationalStatus,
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
    String? operationalStatus,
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
      operationalStatus: operationalStatus ?? this.operationalStatus,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  String toString() =>
      'PanelModel($name | V:${voltage.toStringAsFixed(1)} A:${current.toStringAsFixed(1)} '
      'W:${power.toStringAsFixed(0)} | T:${temperature.toStringAsFixed(0)}C | '
      'efficiency:${efficiency.toStringAsFixed(0)}% | $healthStatus | $operationalStatus)';
}
