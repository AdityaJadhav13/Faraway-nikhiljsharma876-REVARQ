import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';
import '../widgets/scada_overview_section.dart';

/// Analytics screen — live charts, energy production overview, panel health
/// breakdown, and system performance. All state from SystemProvider.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final provider = context.watch<SystemProvider>();
    final system = provider.system;

    final healthyPct = system.panels.isEmpty
        ? 0.0
        : system.healthyPanelCount / system.panels.length * 100;

    // Max power from live data gives meaningful bar widths
    final maxPower = system.panels.isEmpty
        ? AppConstants.panelRatedPowerW
        : system.panels
              .map((p) => p.power)
              .reduce((a, b) => a > b ? a : b)
              .clamp(AppConstants.panelRatedPowerW * 0.5, double.infinity);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Live SCADA charts ──────────────────────────────────────────────
          ScadaOverviewSection(
            system: system,
            history: provider.history,
            events: provider.events,
          ),
          const SizedBox(height: 20),

          // ── Header ────────────────────────────────────────────────────────
          _darkCard(
            padding: isWide ? 24 : 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Analytics',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'System performance & energy analytics',
                  style: TextStyle(fontSize: 13, color: AppColors.slate400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Summary metrics ───────────────────────────────────────────────
          _ResponsiveGrid(
            cols: isWide ? 3 : 2,
            spacing: 12,
            children: [
              _MetricTile(
                'Energy Today',
                '${system.todayEnergyKWh.toStringAsFixed(2)} kWh',
                Icons.bolt,
                AppColors.neonGreen,
                AppColors.neonGreen.withValues(alpha: 0.12),
              ),
              _MetricTile(
                'Fleet Health',
                '${healthyPct.toStringAsFixed(0)}%',
                Icons.health_and_safety_outlined,
                AppColors.cyan400,
                AppColors.cyan400.withValues(alpha: 0.12),
              ),
              _MetricTile(
                'Active Faults',
                '${system.faultPanelCount}',
                Icons.error_outline,
                system.faultPanelCount > 0
                    ? AppColors.red400
                    : AppColors.slate400,
                (system.faultPanelCount > 0 ? AppColors.red400 : AppColors.slate400)
                    .withValues(alpha: 0.12),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Per-panel power breakdown ──────────────────────────────────────
          _darkCard(
            padding: isWide ? 24 : 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bar_chart_outlined,
                      size: 15,
                      color: AppColors.slate500,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'PANEL POWER BREAKDOWN',
                      style: TextStyle(
                        fontSize: isWide ? 11 : 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate500,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'max ${maxPower.toStringAsFixed(3)} W',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slate600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...system.panels.map((p) {
                  final frac = (p.power / maxPower).clamp(0.0, 1.0);
                  Color barColor;
                  switch (p.healthStatus) {
                    case AppConstants.statusWarning:
                      barColor = AppColors.amber;
                    case AppConstants.statusDegraded:
                    case AppConstants.statusFault:
                      barColor = AppColors.red400;
                    case AppConstants.statusOffline:
                      barColor = AppColors.slate600;
                    default:
                      barColor = AppColors.neonGreen;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              p.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slate300,
                              ),
                            ),
                            Text(
                              '${p.power.toStringAsFixed(3)} W',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: barColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: frac,
                            minHeight: 8,
                            backgroundColor: AppColors.dark600,
                            valueColor: AlwaysStoppedAnimation<Color>(barColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Fleet health distribution ──────────────────────────────────────
          _darkCard(
            padding: isWide ? 24 : 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.monitor_heart_outlined,
                      size: 15,
                      color: AppColors.slate500,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'FLEET HEALTH DISTRIBUTION',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate500,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _HealthBar(
                  healthy: system.healthyPanelCount,
                  warning: system.warningPanelCount,
                  fault: system.faultPanelCount,
                  total: system.panels.length,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static Widget _darkCard({required Widget child, double padding = 20}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: child,
    );
  }
}

// ── Metric Tile ───────────────────────────────────────────────────────────────

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color iconBg;

  const _MetricTile(
    this.label,
    this.value,
    this.icon,
    this.accentColor,
    this.iconBg,
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: accentColor),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.slate500,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: accentColor,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Health Bar ────────────────────────────────────────────────────────────────

class _HealthBar extends StatelessWidget {
  final int healthy, warning, fault, total;

  const _HealthBar({
    required this.healthy,
    required this.warning,
    required this.fault,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox.shrink();

    final hFrac = healthy / total;
    final wFrac = warning / total;
    final fFrac = fault / total;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 18,
            child: Row(
              children: [
                if (hFrac > 0)
                  Expanded(
                    flex: (hFrac * 100).round(),
                    child: Container(color: AppColors.neonGreen),
                  ),
                if (wFrac > 0)
                  Expanded(
                    flex: (wFrac * 100).round(),
                    child: Container(color: AppColors.amber),
                  ),
                if (fFrac > 0)
                  Expanded(
                    flex: (fFrac * 100).round(),
                    child: Container(color: AppColors.red400),
                  ),
                if (hFrac + wFrac + fFrac < 1)
                  Expanded(
                    flex: ((1 - hFrac - wFrac - fFrac) * 100).round(),
                    child: Container(color: AppColors.dark600),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _legend(AppColors.neonGreen, 'Healthy', healthy),
            _legend(AppColors.amber, 'Warning', warning),
            _legend(AppColors.red400, 'Fault', fault),
          ],
        ),
      ],
    );
  }

  Widget _legend(Color color, String label, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '$label ($count)',
          style: const TextStyle(fontSize: 11, color: AppColors.slate400),
        ),
      ],
    );
  }
}

// ── Responsive Grid ───────────────────────────────────────────────────────────

class _ResponsiveGrid extends StatelessWidget {
  final int cols;
  final double spacing;
  final List<Widget> children;

  const _ResponsiveGrid({
    required this.cols,
    required this.spacing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < cols && i + j < children.length; j++) {
        if (j > 0) rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(Expanded(child: children[i + j]));
      }
      final remaining = cols - (children.length - i).clamp(0, cols);
      for (var k = 0; k < remaining; k++) {
        rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(const Expanded(child: SizedBox()));
      }
      if (i > 0) rows.add(SizedBox(height: spacing));
      rows.add(
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: rowChildren),
      );
    }
    return Column(children: rows);
  }
}
