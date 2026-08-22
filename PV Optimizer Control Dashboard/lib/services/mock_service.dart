import 'dart:math';
import '../core/constants/app_constants.dart';
import '../models/panel_model.dart';
import '../models/system_model.dart';
import 'solar_service.dart';

/// Industrial-grade mock implementation of [SolarService].
///
/// Simulates the exact hardware system:
///   • 6 INA219-monitored solar panels via TCA9548A I2C multiplexer
///   • Panel voltage ≈ 9–10 V operating, ~0.1 A current
///   • Shade threshold: voltage < 2 V
///   • Auto topology optimization:
///       0 shaded → 3S2P (hybrid)
///       1 shaded → BYPASS
///       2 shaded → PARALLEL
///       3+ shaded → 3S2P (hybrid)
///   • Periodic automatic shade injection for demo (one panel every ~30 s)
class MockService implements SolarService {
  MockService() {
    _bootTime = DateTime.now();
    _lastEnergyTick = DateTime.now();
    _lastShadeToggle = DateTime.now();
  }

  final _rng = Random();

  late DateTime _bootTime;
  late DateTime _lastEnergyTick;
  late DateTime _lastShadeToggle;

  /// Index of the currently shaded panel (-1 = none).
  int _shadedPanelIndex = -1;

  /// How many seconds between automatic shade demo cycles.
  static const int _shadeCycleSec = 25;

  /// Tracks the last computed topology for change detection.
  String _currentTopology = AppConstants.topologyHybrid;

  // ── Mutable internal state ────────────────────────────────────────────────

  SystemModel _state = _buildInitialState();

  // ── SolarService contract ─────────────────────────────────────────────────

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
      case 'set_topology':
        final topology = payload?['topology'] as String?;
        if (topology != null && AppConstants.topologyModes.contains(topology)) {
          _state = _state.copyWith(
            topology: topology,
            lastUpdated: DateTime.now(),
          );
          _currentTopology = topology;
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

  // ── Main simulation tick ──────────────────────────────────────────────────

  SystemModel _tick(SystemModel s) {
    final now = DateTime.now();
    final dtSeconds = now.difference(_lastEnergyTick).inMilliseconds / 1000.0;
    _lastEnergyTick = now;

    // --- Demo shade cycling ---
    // Every _shadeCycleSec seconds, rotate which panel is shaded.
    final sinceShadeToggle = now.difference(_lastShadeToggle).inSeconds;
    if (sinceShadeToggle >= _shadeCycleSec) {
      _lastShadeToggle = now;
      if (_shadedPanelIndex == -1) {
        // Start shading a random panel
        _shadedPanelIndex = _rng.nextInt(s.panels.length);
      } else {
        // Clear the shade (panel recovers)
        _shadedPanelIndex = -1;
      }
    }

    // 1. Apply fluctuations to each panel
    final updatedPanels = List<PanelModel>.generate(s.panels.length, (index) {
      final shaded = (index == _shadedPanelIndex);
      return _fluctuatePanel(s.panels[index], isShaded: shaded);
    });

    // 2. Count shaded panels (voltage < threshold)
    final shadedCount = updatedPanels
        .where((p) => p.voltage < AppConstants.shadedVoltageThreshold)
        .length;

    // 3. Determine topology based on shade count (auto-optimization)
    final optimizedTopology = _optimizeTopology(shadedCount);
    if (optimizedTopology != _currentTopology) {
      _currentTopology = optimizedTopology;
    }

    // 4. Mark panels as ACTIVE / SHADED / BYPASSED based on topology + voltage
    final processedPanels = _applyTopologyStatus(
      updatedPanels,
      optimizedTopology,
    );

    // 5. Aggregate power
    final activeForPower = processedPanels
        .where(
          (p) =>
              p.operationalStatus == AppConstants.panelActive ||
              p.operationalStatus == AppConstants.panelShaded,
        )
        .toList();
    final totalW = activeForPower.fold<double>(
      0,
      (sum, p) => sum + p.voltage * p.current,
    );
    final totalKw = totalW / 1000.0;
    final mpptKw = totalKw * (0.94 + _rng.nextDouble() * 0.04);
    final loadKw = (0.04 + _rng.nextDouble() * 0.03).clamp(0.0, totalKw + 0.03);
    final sysEta = totalKw > 0 ? (mpptKw / totalKw * 100).clamp(0, 100) : 0.0;

    // 6. Battery & energy accumulators
    final netKw = mpptKw - loadKw;
    final socDelta = netKw * dtSeconds / 3600.0 / 0.05 * 100; // 0.05 kWh bank
    final newSOC = (s.batterySOC + socDelta).clamp(5.0, 100.0);
    final newBatV = 10.0 + (newSOC / 100.0) * 2.0; // 10–12 V bank
    final energyDeltaKwh = totalKw * dtSeconds / 3600.0;
    final newTodayKwh = s.todayEnergyKWh + energyDeltaKwh;
    final newLifetimeKwh = s.totalLifetimeEnergyKWh + energyDeltaKwh;

    // 7. System status
    final anyFault = processedPanels.any(
      (p) => p.healthStatus == AppConstants.statusFault,
    );
    final anyWarning = processedPanels.any(
      (p) =>
          p.healthStatus == AppConstants.statusWarning ||
          p.healthStatus == AppConstants.statusDegraded,
    );
    final newStatus = anyFault
        ? AppConstants.systemFault
        : anyWarning
        ? AppConstants.systemWarning
        : AppConstants.systemHealthy;

    final faults = processedPanels
        .where(
          (p) =>
              p.healthStatus == AppConstants.statusFault ||
              p.healthStatus == AppConstants.statusOffline,
        )
        .length;

    return s.copyWith(
      panels: processedPanels,
      topology: optimizedTopology,
      totalPvPower: double.parse(totalW.toStringAsFixed(2)),
      mpptOutputPower: double.parse((mpptKw * 1000.0).toStringAsFixed(2)),
      loadPower: double.parse((loadKw * 1000.0).toStringAsFixed(2)),
      systemEfficiency: double.parse(sysEta.toStringAsFixed(1)),
      batterySOC: double.parse(newSOC.toStringAsFixed(1)),
      batteryVoltage: double.parse(newBatV.toStringAsFixed(2)),
      todayEnergyKWh: double.parse(newTodayKwh.toStringAsFixed(5)),
      totalLifetimeEnergyKWh: double.parse(newLifetimeKwh.toStringAsFixed(5)),
      faultCount: faults,
      status: newStatus,
      isConnected: true,
      uptime: now.difference(_bootTime),
      lastUpdated: now,
    );
  }

  // ── Topology optimization per hardware spec ───────────────────────────────

  /// Returns the optimal topology string for the given shaded panel count.
  ///
  /// Rules (from the hardware spec):
  ///   0 shaded  → 3S2P (hybrid)
  ///   1 shaded  → BYPASS
  ///   2 shaded  → PARALLEL
  ///   3+ shaded → 3S2P (hybrid)
  String _optimizeTopology(int shadedCount) {
    switch (shadedCount) {
      case 0:
        return AppConstants.topologyHybrid; // 3S2P
      case 1:
        return AppConstants.topologyBypass;
      case 2:
        return AppConstants.topologyParallel;
      default:
        return AppConstants.topologyHybrid; // 3S2P for 3+ shaded
    }
  }

  /// Assigns ACTIVE / SHADED / BYPASSED operationalStatus based on topology.
  List<PanelModel> _applyTopologyStatus(
    List<PanelModel> panels,
    String topology,
  ) {
    return panels.map((panel) {
      final isLowVoltage =
          panel.voltage < AppConstants.shadedVoltageThreshold;

      if (!isLowVoltage) {
        return panel.copyWith(
          operationalStatus: AppConstants.panelActive,
          healthStatus: AppConstants.statusHealthy,
          isOn: true,
        );
      }

      // Panel is shaded (low voltage)
      if (topology == AppConstants.topologyBypass) {
        // Bypass shaded panel — relay opens, it's electrically skipped
        return panel.copyWith(
          operationalStatus: AppConstants.panelBypassed,
          healthStatus: AppConstants.statusOffline,
          isOn: false,
        );
      }

      // In PARALLEL or 3S2P — shaded panel still in circuit, status SHADED
      return panel.copyWith(
        operationalStatus: AppConstants.panelShaded,
        healthStatus: AppConstants.statusWarning,
        isOn: true,
      );
    }).toList();
  }

  // ── Per-panel simulation ──────────────────────────────────────────────────

  PanelModel _fluctuatePanel(PanelModel p, {required bool isShaded}) {
    if (isShaded) {
      // Panel under shade — voltage drops well below 2V
      final shadedV = (0.1 + _rng.nextDouble() * 0.8).clamp(0.0, 1.5);
      final shadedA = (0.005 + _rng.nextDouble() * 0.01).clamp(0.0, 0.05);
      final newTemp = (p.temperature + 0.05).clamp(25.0, 85.0);
      return p.copyWith(
        voltage: double.parse(shadedV.toStringAsFixed(2)),
        current: double.parse(shadedA.toStringAsFixed(3)),
        temperature: double.parse(newTemp.toStringAsFixed(1)),
        efficiency: double.parse(
          (shadedV / AppConstants.panelMaxVoltage * 100).toStringAsFixed(1),
        ),
        healthStatus: AppConstants.statusWarning,
        operationalStatus: AppConstants.panelShaded,
        lastUpdated: DateTime.now(),
      );
    }

    if (!p.isOn) {
      final coolTemp = (p.temperature - 0.3).clamp(25.0, 80.0);
      return p.copyWith(
        voltage: 0,
        current: 0,
        temperature: coolTemp,
        lastUpdated: DateTime.now(),
      );
    }

    // Normal operating panel: 7–10 V, ~0.08–0.12 A
    final vDelta = (_rng.nextDouble() - 0.5) * 0.4;
    final aDelta = (_rng.nextDouble() - 0.5) * 0.02;
    final newV = (p.voltage + vDelta).clamp(7.0, 10.0);
    final newA = (p.current + aDelta).clamp(0.08, 0.12);
    final tempRise = 0.05 + _rng.nextDouble() * 0.1;
    final newTemp = (p.temperature + tempRise).clamp(25.0, 70.0);
    final tempDerating = (newTemp - 25.0) * 0.004;
    final newEta = ((newV / AppConstants.panelMaxVoltage) * 100 - tempDerating)
        .clamp(60.0, 100.0);

    var newHealth = AppConstants.statusHealthy;
    if (newTemp > 65.0) newHealth = AppConstants.statusWarning;

    return p.copyWith(
      voltage: double.parse(newV.toStringAsFixed(2)),
      current: double.parse(newA.toStringAsFixed(3)),
      temperature: double.parse(newTemp.toStringAsFixed(1)),
      efficiency: double.parse(newEta.toStringAsFixed(1)),
      healthStatus: newHealth,
      lastUpdated: DateTime.now(),
    );
  }

  // ── Emergency shutdown ────────────────────────────────────────────────────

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

  // ── Initial state: 6 INA219-monitored panels at hardware voltages ─────────

  static SystemModel _buildInitialState() {
    // Each panel: ~9–10 V operating, ~0.1 A (INA219 measured)
    final panels = <PanelModel>[
      PanelModel(
        id: 1,
        name: 'PV1',
        isOn: true,
        voltage: 9.42,
        current: 0.098,
        temperature: 32.0,
        efficiency: 94.2,
        healthStatus: AppConstants.statusHealthy,
        operationalStatus: AppConstants.panelActive,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 2,
        name: 'PV2',
        isOn: true,
        voltage: 9.18,
        current: 0.096,
        temperature: 33.5,
        efficiency: 91.8,
        healthStatus: AppConstants.statusHealthy,
        operationalStatus: AppConstants.panelActive,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 3,
        name: 'PV3',
        isOn: true,
        voltage: 9.67,
        current: 0.101,
        temperature: 31.0,
        efficiency: 96.7,
        healthStatus: AppConstants.statusHealthy,
        operationalStatus: AppConstants.panelActive,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 4,
        name: 'PV4',
        isOn: true,
        voltage: 9.33,
        current: 0.099,
        temperature: 34.0,
        efficiency: 93.3,
        healthStatus: AppConstants.statusHealthy,
        operationalStatus: AppConstants.panelActive,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 5,
        name: 'PV5',
        isOn: true,
        voltage: 9.55,
        current: 0.100,
        temperature: 32.5,
        efficiency: 95.5,
        healthStatus: AppConstants.statusHealthy,
        operationalStatus: AppConstants.panelActive,
        lastUpdated: DateTime.now(),
      ),
      PanelModel(
        id: 6,
        name: 'PV6',
        isOn: true,
        voltage: 9.21,
        current: 0.097,
        temperature: 33.0,
        efficiency: 92.1,
        healthStatus: AppConstants.statusHealthy,
        operationalStatus: AppConstants.panelActive,
        lastUpdated: DateTime.now(),
      ),
    ];

    final totalW = panels.fold<double>(
      0,
      (s, p) => s + p.voltage * p.current,
    );

    return SystemModel(
      masterOn: true,
      mode: AppConstants.modeAuto,
      status: AppConstants.systemOptimizing,
      topology: AppConstants.topologyHybrid,
      switchState: 'stable',
      controlSource: 'auto',
      relays: [true, true, true, true, true, true],
      panels: panels,
      isConnected: true,
      lastUpdated: DateTime.now(),
      totalPvPower: double.parse(totalW.toStringAsFixed(2)),
      mpptOutputPower: double.parse((totalW * 0.96).toStringAsFixed(2)),
      batteryVoltage: 11.2,
      batterySOC: 72.0,
      loadPower: 5.0,
      systemEfficiency: 96.0,
      todayEnergyKWh: 0.0032,
      totalLifetimeEnergyKWh: 1.847,
      faultCount: 0,
      uptime: Duration.zero,
    );
  }
}
