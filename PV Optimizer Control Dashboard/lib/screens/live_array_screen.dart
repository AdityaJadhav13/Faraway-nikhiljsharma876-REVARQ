import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/panel_model.dart';
import '../providers/system_provider.dart';

class LiveArrayScreen extends StatefulWidget {
  const LiveArrayScreen({super.key});

  @override
  State<LiveArrayScreen> createState() => _LiveArrayScreenState();
}

class _LiveArrayScreenState extends State<LiveArrayScreen> {
  PanelModel? _selectedPanel;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SystemProvider>();
    final system = provider.system;
    final panels = system.panels;
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final topology = system.topology.toUpperCase();
    final switchState = system.switchState.toUpperCase();
    final controlSource = system.controlSource.toUpperCase();
    final relays = system.relays.isNotEmpty
        ? system.relays
        : panels.map((panel) => panel.isOn).toList();
    final relayOnCount = relays.where((relay) => relay).length;
    final lastSwitchAge = system.lastSwitchTs == null
        ? null
        : DateTime.now().difference(system.lastSwitchTs!).inSeconds;

    final activePanels = panels.where((panel) => panel.isOn).toList();
    final totalVoltage = activePanels.fold<double>(
      0.0,
      (sum, panel) => sum + panel.voltage,
    );
    final avgEfficiency = activePanels.isEmpty
        ? 0.0
        : activePanels.fold<double>(
                0.0,
                (sum, panel) => sum + panel.efficiency,
              ) /
              activePanels.length;

    final statusColor = provider.isSimulated
        ? AppColors.amber
        : system.isConnected
        ? AppColors.neonGreen
        : AppColors.red500;
    final statusText = provider.isSimulated
        ? 'SIMULATED'
        : system.isConnected
        ? 'LIVE'
        : 'OFFLINE';

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.all(isWide ? 20 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Live Solar Array',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (provider.isFetching)
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: AppColors.cyan400,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      provider.isSimulated
                          ? 'Displaying simulated 6-panel data until the ESP32 responds on /api.'
                          : 'Displaying live panel readings from ${AppConstants.apiBaseUrl}/api.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _statsRow(
                isWide: isWide,
                totalVoltage: totalVoltage,
                activeCount: activePanels.length,
                totalCount: panels.length,
                avgEfficiency: avgEfficiency,
              ),
              const SizedBox(height: 14),
              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.settings_input_component,
                          size: 16,
                          color: AppColors.slate500,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'TOPOLOGY & SWITCHING',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate500,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _techBadge(
                          Icons.hub_outlined,
                          'TOPOLOGY',
                          topology,
                          AppColors.cyan400,
                        ),
                        _techBadge(
                          Icons.sync_alt,
                          'SWITCH',
                          switchState,
                          switchState == 'SWITCHING'
                              ? AppColors.amber
                              : AppColors.neonGreen,
                        ),
                        _techBadge(
                          Icons.tune,
                          'CONTROL',
                          controlSource,
                          AppColors.blue300,
                        ),
                        _techBadge(
                          Icons.power_settings_new,
                          'RELAYS',
                          '$relayOnCount/${relays.length}',
                          AppColors.purple600,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (lastSwitchAge != null)
                      Text(
                        'Last switch event ${lastSwitchAge < 2 ? 'just now' : '$lastSwitchAge s ago'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.slate500,
                        ),
                      ),
                    if (lastSwitchAge != null) const SizedBox(height: 12),
                    _RelayMap(relays: relays),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.solar_power,
                          size: 16,
                          color: AppColors.slate500,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'PANEL GRID',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate500,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${panels.length} detected',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.slate500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (panels.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(18),
                        child: Center(
                          child: Text(
                            'Waiting for ESP32 panel data...',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.slate500,
                            ),
                          ),
                        ),
                      )
                    else
                      _panelGrid(panels, isWide),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.bar_chart,
                          size: 16,
                          color: AppColors.slate500,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'VOLTAGE COMPARISON',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate500,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (panels.isEmpty)
                      const Text(
                        'No readings available yet.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.slate500,
                        ),
                      )
                    else
                      ...panels.map((panel) => _VoltageBar(panel: panel)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_selectedPanel != null)
          _panelModal(_selectedPanel!, provider.isSimulated),
      ],
    );
  }

  Widget _statsRow({
    required bool isWide,
    required double totalVoltage,
    required int activeCount,
    required int totalCount,
    required double avgEfficiency,
  }) {
    final cards = [
      _StatCard(
        icon: Icons.electric_bolt,
        color: AppColors.neonGreen,
        title: 'Total Voltage',
        value: '${totalVoltage.toStringAsFixed(2)} V',
        subtitle: 'Combined active panel voltage',
      ),
      _StatCard(
        icon: Icons.grid_view_rounded,
        color: AppColors.cyan400,
        title: 'Panels Online',
        value: '$activeCount / $totalCount',
        subtitle: totalCount == 0
            ? 'No panels detected'
            : '${totalCount - activeCount} offline',
      ),
      _StatCard(
        icon: Icons.speed,
        color: AppColors.amber,
        title: 'Average Efficiency',
        value: '${avgEfficiency.toStringAsFixed(0)}%',
        subtitle: 'Computed from live voltage levels',
      ),
    ];

    if (isWide) {
      return Row(
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 12),
          Expanded(child: cards[1]),
          const SizedBox(width: 12),
          Expanded(child: cards[2]),
        ],
      );
    }

    return Column(
      children: [
        cards[0],
        const SizedBox(height: 10),
        cards[1],
        const SizedBox(height: 10),
        cards[2],
      ],
    );
  }

  Widget _panelGrid(List<PanelModel> panels, bool isWide) {
    final columns = isWide ? 3 : 2;
    final rows = <Widget>[];

    for (var i = 0; i < panels.length; i += columns) {
      final cells = <Widget>[];
      final slice = panels.skip(i).take(columns).toList();

      for (var index = 0; index < slice.length; index++) {
        if (index > 0) {
          cells.add(const SizedBox(width: 12));
        }
        final panel = slice[index];
        cells.add(
          Expanded(
            child: _PanelTile(
              panel: panel,
              onTap: () => setState(() => _selectedPanel = panel),
            ),
          ),
        );
      }

      for (var index = slice.length; index < columns; index++) {
        if (cells.isNotEmpty) {
          cells.add(const SizedBox(width: 12));
        }
        cells.add(const Expanded(child: SizedBox()));
      }

      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: 12));
      }
      rows.add(
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells),
      );
    }

    return Column(children: rows);
  }

  Widget _panelModal(PanelModel panel, bool isSimulated) {
    final stateColor = panel.isOn ? AppColors.neonGreen : AppColors.slate600;

    return GestureDetector(
      onTap: () => setState(() => _selectedPanel = null),
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 420,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.dark800,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: stateColor.withValues(alpha: 0.35)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          panel.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _selectedPanel = null),
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.slate400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          panel.voltage.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: 46,
                            fontWeight: FontWeight.bold,
                            color: stateColor,
                            letterSpacing: -2,
                          ),
                        ),
                        const Text(
                          'Volts',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.slate400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricBox(
                          label: 'Status',
                          value: panel.isOn ? 'ACTIVE' : 'OFF',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricBox(
                          label: 'Efficiency',
                          value: '${panel.efficiency.toStringAsFixed(0)}%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricBox(
                          label: 'Current',
                          value: '${panel.current.toStringAsFixed(2)} A',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MetricBox(
                          label: 'Temperature',
                          value: '${panel.temperature.toStringAsFixed(1)} °C',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MetricBox(
                    label: 'Health',
                    value: panel.healthStatus.toUpperCase(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.dark700,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      isSimulated
                          ? 'Simulated data is being shown because the ESP32 is not currently reachable.'
                          : 'Live data is being read from ${AppConstants.apiBaseUrl}/api.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.slate400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final String subtitle;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.slate500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: AppColors.slate500),
          ),
        ],
      ),
    );
  }
}

class _PanelTile extends StatelessWidget {
  final PanelModel panel;
  final VoidCallback onTap;

  const _PanelTile({required this.panel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = panel.isOn
        ? panel.healthStatus == AppConstants.statusHealthy
              ? AppColors.neonGreen
              : AppColors.amber
        : AppColors.slate600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.dark700,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    panel.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              panel.isOn ? '${panel.voltage.toStringAsFixed(2)} V' : 'OFF',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: accent,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (panel.efficiency / 100).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AppColors.dark600,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              panel.healthStatus.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: accent,
                letterSpacing: 0.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoltageBar extends StatelessWidget {
  final PanelModel panel;

  const _VoltageBar({required this.panel});

  @override
  Widget build(BuildContext context) {
    final color = panel.isOn ? AppColors.neonGreen : AppColors.slate600;
    final value = (panel.voltage / AppConstants.panelMaxVoltage).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              panel.name,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.slate400,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 18,
                backgroundColor: AppColors.dark600,
                valueColor: AlwaysStoppedAnimation<Color>(
                  color.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 58,
            child: Text(
              '${panel.voltage.toStringAsFixed(2)} V',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;

  const _MetricBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.dark700,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.slate500,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _RelayMap extends StatelessWidget {
  final List<bool> relays;

  const _RelayMap({required this.relays});

  @override
  Widget build(BuildContext context) {
    if (relays.isEmpty) {
      return const Text(
        'Relay map not available from ESP32 payload.',
        style: TextStyle(fontSize: 12, color: AppColors.slate500),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(relays.length, (index) {
        final state = relays[index];
        final color = state ? AppColors.neonGreen : AppColors.slate600;
        return Container(
          width: 98,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Relay ${index + 1}',
                style: const TextStyle(fontSize: 10, color: AppColors.slate400),
              ),
              const SizedBox(height: 3),
              Text(
                state ? 'CLOSED' : 'OPEN',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

Widget _techBadge(IconData icon, String label, String value, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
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
          ),
        ),
      ],
    ),
  );
}
