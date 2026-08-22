import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';
import '../widgets/status_banner.dart';
import '../widgets/master_control_card.dart';
import '../widgets/power_flow_widget.dart';
import '../widgets/panel_card.dart';
import '../widgets/scada_overview_section.dart';
import '../widgets/system_summary_card.dart';
import '../widgets/alerts_card.dart';

/// Solar Intelligence Control Centre — the primary operational screen.
///
/// Sections (top → bottom):
///   1. StatusBanner          — live condition + mode + uptime
///   2. ControlDisabledBanner — shown on fault / disconnect
///   3. MasterControlCard     — power, mode, topology, emergency stop
///   4. PowerFlowWidget       — PV → MPPT → Battery → Load
///   5. Panel Control Grid    — per-panel telemetry & toggle
///   6. SystemSummaryCard     — energy & power metrics
///   7. AlertsCard            — real event log from SystemProvider
class HomeScreen extends StatefulWidget {
  final Function(String) setActiveScreen;
  const HomeScreen({super.key, required this.setActiveScreen});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Execute a provider command; surface [ControlException] as a SnackBar.
  /// No other async logic lives in the widget layer.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on ControlException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: AppColors.red800,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'DISMISS',
            textColor: AppColors.red200,
            onPressed: () {},
          ),
        ),
      );
    } catch (_) {
      // Non-control errors are logged by the provider; the UI stays stable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SystemProvider>();
    final s = provider.system;
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final isDesktop =
        MediaQuery.of(context).size.width >= AppConstants.desktopBreakpoint;

    // Panel toggles are only active in MANUAL mode without a fault.
    final controlsEnabled =
        s.isConnected &&
        s.status != AppConstants.systemFault &&
        s.mode == AppConstants.modeManual;

    // Surface provider rollback errors once via SnackBar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final err = provider.lastError;
      if (err != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
            backgroundColor: AppColors.slate700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
        provider.clearError();
      }
    });

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Status Banner
          StatusBanner(
            systemStatus: s.status,
            isConnected: s.isConnected,
            mode: s.mode,
            uptime: s.uptime,
            lastUpdated: s.lastUpdated,
          ),
          const SizedBox(height: 12),

          // 1b. ESP32 live status + total system voltage
          const SizedBox(height: 8),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: _EspLiveCard(
                    system: s,
                    isFetching: provider.isFetching,
                    isSimulated: provider.isSimulated,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: _TotalVoltageCard(system: s)),
              ],
            )
          else
            Column(
              children: [
                _EspLiveCard(
                  system: s,
                  isFetching: provider.isFetching,
                  isSimulated: provider.isSimulated,
                ),
                const SizedBox(height: 12),
                _TotalVoltageCard(system: s),
              ],
            ),
          const SizedBox(height: 8),

          ScadaOverviewSection(
            system: s,
            history: provider.history,
            events: provider.events,
          ),
          const SizedBox(height: 12),

          // 2. Control-disabled warning
          if (!s.isConnected || s.status == AppConstants.systemFault)
            _ControlDisabledBanner(
              isDisconnected: !s.isConnected,
              isFault: s.status == AppConstants.systemFault,
            ),
          if (!s.isConnected || s.status == AppConstants.systemFault)
            const SizedBox(height: 12),

          // Wide layout (tablet / desktop)
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: isDesktop ? 380 : 320,
                  child: Column(
                    children: [
                      _buildMasterCard(s, provider),
                      const SizedBox(height: 12),
                      PowerFlowWidget(system: s),
                      const SizedBox(height: 12),
                      AlertsCard(events: provider.events),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      _PanelGrid(
                        panels: s.panels,
                        controlsEnabled: controlsEnabled,
                        cols: 2,
                        onToggle: (id) => _run(() => provider.togglePanel(id)),
                      ),
                      const SizedBox(height: 12),
                      SystemSummaryCard(system: s),
                    ],
                  ),
                ),
              ],
            )
          else
            // Mobile single column
            Column(
              children: [
                _buildMasterCard(s, provider),
                const SizedBox(height: 12),
                PowerFlowWidget(system: s),
                const SizedBox(height: 12),
                _PanelGrid(
                  panels: s.panels,
                  controlsEnabled: controlsEnabled,
                  cols: 2,
                  onToggle: (id) => _run(() => provider.togglePanel(id)),
                ),
                const SizedBox(height: 12),
                SystemSummaryCard(system: s),
                const SizedBox(height: 12),
                AlertsCard(events: provider.events),
              ],
            ),

          const SizedBox(height: 12),
          _QuickNav(setActiveScreen: widget.setActiveScreen),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMasterCard(dynamic s, SystemProvider provider) {
    return MasterControlCard(
      masterOn: s.masterOn as bool,
      mode: s.mode as String,
      topology: s.topology as String,
      controlsEnabled:
          (s.isConnected as bool) && s.status != AppConstants.systemFault,
      onMasterToggle: () => _run(provider.toggleMaster),
      onModeChange: (m) => _run(() => provider.setMode(m)),
      onTopologyChange: (t) => _run(() => provider.setTopology(t)),
      onEmergencyShutdown: () => _run(provider.emergencyShutdown),
    );
  }
}

// ── ESP32 Live Voltage Card ───────────────────────────────────────────────────

class _EspLiveCard extends StatelessWidget {
  final dynamic system;
  final bool isFetching;
  final bool isSimulated;
  const _EspLiveCard({
    required this.system,
    required this.isFetching,
    required this.isSimulated,
  });

  @override
  Widget build(BuildContext context) {
    final panels = (system.panels as List);
    final isConnected = system.isConnected as bool;
    final lastUpdated = system.lastUpdated as DateTime;
    final topology = (system.topology as String?)?.toUpperCase() ?? 'HYBRID';
    final switchState =
        (system.switchState as String?)?.toUpperCase() ?? 'STABLE';
    final controlSource =
        (system.controlSource as String?)?.toUpperCase() ?? 'AUTO';
    final relays = (system.relays as List<dynamic>? ?? [])
        .map((e) => e == true)
        .toList();
    final relayOnCount = relays.where((r) => r).length;
    final diff = DateTime.now().difference(lastUpdated).inSeconds;
    final apiHost = AppConstants.apiBaseUrl
        .replaceFirst('http://', '')
        .replaceFirst('https://', '');

    // Decide indicator colour/label based on simulation state
    final Color dotColor;
    final String label;
    if (isSimulated) {
      dotColor = AppColors.amber;
      label = 'ESP32 SIMULATED — awaiting $apiHost';
    } else if (isConnected) {
      dotColor = AppColors.neonGreen;
      label = 'ESP32 LIVE — $apiHost';
    } else {
      dotColor = AppColors.red500;
      label = 'ESP32 OFFLINE';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dotColor.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row — wrapped to prevent overflow
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                  boxShadow: !isSimulated && isConnected
                      ? [
                          BoxShadow(
                            color: AppColors.neonGreen.withValues(alpha: 0.6),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: dotColor,
                  letterSpacing: 0.8,
                ),
              ),
              if (isSimulated)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'SIM',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      color: AppColors.amber,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              if (isFetching)
                const SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: AppColors.cyan400,
                  ),
                ),
              Text(
                diff < 5 ? 'just now' : '${diff}s ago',
                style: const TextStyle(fontSize: 10, color: AppColors.slate500),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _metaBadge(
                Icons.hub_outlined,
                'TOPOLOGY',
                topology,
                AppColors.cyan400,
              ),
              _metaBadge(
                Icons.sync_alt,
                'SWITCH',
                switchState,
                switchState == 'SWITCHING'
                    ? AppColors.amber
                    : AppColors.neonGreen,
              ),
              _metaBadge(
                Icons.tune,
                'CONTROL',
                controlSource,
                AppColors.blue300,
              ),
              _metaBadge(
                Icons.power_settings_new,
                'RELAYS',
                relays.isEmpty ? 'N/A' : '$relayOnCount/${relays.length} ON',
                AppColors.purple600,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Panel voltage chips
          if (panels.isEmpty)
            const Text(
              'Waiting for panel data…',
              style: TextStyle(fontSize: 12, color: AppColors.slate500),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: panels.map<Widget>((p) {
                final v = (p.voltage as double).toStringAsFixed(2);
                final on = p.isOn as bool;
                return SizedBox(
                  width: 110,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: on
                          ? AppColors.green900.withValues(alpha: 0.3)
                          : AppColors.dark600,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: on
                            ? AppColors.neonGreen.withValues(alpha: 0.3)
                            : AppColors.dark500,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          p.name as String,
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppColors.slate400,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$v V',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: on
                                  ? AppColors.neonGreen
                                  : AppColors.slate500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          on ? 'ACTIVE' : 'OFF',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: on ? AppColors.green400 : AppColors.slate600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _metaBadge(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalVoltageCard extends StatelessWidget {
  final dynamic system;
  const _TotalVoltageCard({required this.system});

  @override
  Widget build(BuildContext context) {
    final totalVoltage = (system.panels as List)
        .fold<double>(0.0, (sum, panel) => sum + ((panel.voltage as num?)?.toDouble() ?? 0.0));
    final activeCount = (system.activePanelCount as int?) ?? 0;
    final totalCount = (system.panels as List).length;
    final topology = (system.topology as String?)?.toUpperCase() ?? 'HYBRID';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.neonGreen.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonGreen.withValues(alpha: 0.06),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bolt, size: 16, color: AppColors.neonGreen),
              SizedBox(width: 8),
              Text(
                'TOTAL SYSTEM VOLTAGE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate400,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            totalVoltage.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w800,
              color: AppColors.neonGreen,
              letterSpacing: -1.5,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Volts',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.slate500,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.dark700,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _VoltageMeta(
                    label: 'Active Panels',
                    value: '$activeCount / $totalCount',
                  ),
                ),
                Container(width: 1, height: 26, color: AppColors.dark600),
                Expanded(
                  child: _VoltageMeta(
                    label: 'Topology',
                    value: topology,
                    alignEnd: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VoltageMeta extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _VoltageMeta({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.slate500,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

// ── Control Disabled Banner ───────────────────────────────────────────────────

class _ControlDisabledBanner extends StatelessWidget {
  final bool isDisconnected, isFault;
  const _ControlDisabledBanner({
    required this.isDisconnected,
    required this.isFault,
  });

  @override
  Widget build(BuildContext context) {
    final color = isFault ? AppColors.red500 : AppColors.amber;
    final msg = isFault
        ? 'FAULT DETECTED — All controls locked for safety'
        : 'HARDWARE DISCONNECTED — Control Disabled';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(
            isFault ? Icons.emergency : Icons.wifi_off,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              msg,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Panel Grid ────────────────────────────────────────────────────────────────

class _PanelGrid extends StatelessWidget {
  final List panels;
  final bool controlsEnabled;
  final int cols;
  final void Function(int id) onToggle;

  const _PanelGrid({
    required this.panels,
    required this.controlsEnabled,
    required this.cols,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    if (panels.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.dark800,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.dark600),
        ),
        child: const Center(
          child: Text(
            'No panels detected',
            style: TextStyle(color: AppColors.slate500, fontSize: 13),
          ),
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < panels.length; i += cols) {
      final cells = <Widget>[];
      for (var j = 0; j < cols && i + j < panels.length; j++) {
        if (j > 0) cells.add(const SizedBox(width: 10));
        final p = panels[i + j];
        cells.add(
          Expanded(
            child: PanelCard(
              panel: p,
              controlsEnabled: controlsEnabled,
              onToggle: () => onToggle(p.id as int),
            ),
          ),
        );
      }
      // Pad incomplete last row.
      final inRow = (panels.length - i).clamp(0, cols);
      for (var k = inRow; k < cols; k++) {
        cells.add(const SizedBox(width: 10));
        cells.add(const Expanded(child: SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells),
      );
    }
    return Column(children: rows);
  }
}

// ── Quick Nav ─────────────────────────────────────────────────────────────────

class _QuickNav extends StatelessWidget {
  final Function(String) setActiveScreen;
  const _QuickNav({required this.setActiveScreen});

  @override
  Widget build(BuildContext context) {
    final items = [
      _QN('analytics', Icons.bar_chart_outlined, 'Analytics'),
      _QN('ai', Icons.psychology_outlined, 'AI'),
      _QN('health', Icons.monitor_heart_outlined, 'Health'),
      _QN('settings', Icons.settings_outlined, 'Settings'),
    ];
    return Row(
      children: items.map((item) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: item == items.last ? 0 : 8),
            child: GestureDetector(
              onTap: () => setActiveScreen(item.id),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.dark800,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.dark600),
                ),
                child: Column(
                  children: [
                    Icon(item.icon, size: 18, color: AppColors.slate400),
                    const SizedBox(height: 4),
                    Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slate500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QN {
  final String id, label;
  final IconData icon;
  const _QN(this.id, this.icon, this.label);
}
