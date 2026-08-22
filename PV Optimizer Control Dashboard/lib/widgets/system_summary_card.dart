import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/system_model.dart';

/// Compact power + energy summary card for the Control Centre.
class SystemSummaryCard extends StatelessWidget {
  final SystemModel system;
  const SystemSummaryCard({super.key, required this.system});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    return Container(
      padding: EdgeInsets.all(isWide ? 20 : 14),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.insights, size: 14, color: AppColors.slate500),
              SizedBox(width: 6),
              Text(
                'SYSTEM SUMMARY',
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

          // Efficiency ring + metrics side-by-side on wide
          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _EfficiencyRing(efficiency: system.systemEfficiency),
                    const SizedBox(width: 20),
                    Expanded(child: _metricGrid(context)),
                  ],
                )
              : Column(
                  children: [
                    _EfficiencyRing(efficiency: system.systemEfficiency),
                    const SizedBox(height: 14),
                    _metricGrid(context),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _metricGrid(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;
    final cols = isWide ? 3 : 2;
    final totalVoltage = system.panels.fold<double>(
      0.0,
      (sum, panel) => sum + panel.voltage,
    );
    final metrics = [
      _M(
        'Total Voltage',
        '${totalVoltage.toStringAsFixed(2)} V',
        AppColors.neonGreen,
      ),
      _M(
        'Active Panels',
        '${system.panels.where((p) => p.isOn).length} / ${system.panels.length}',
        AppColors.cyan400,
      ),
      _M(
        'Battery',
        '${system.batteryVoltage.toStringAsFixed(1)} V',
        AppColors.blue300,
      ),
      _M(
        'Battery SOC',
        '${system.batterySOC.toStringAsFixed(0)} %',
        AppColors.green400,
      ),
      _M(
        'Today',
        '${system.todayEnergyKWh.toStringAsFixed(2)} kWh',
        AppColors.amber,
      ),
      _M(
        'Lifetime',
        '${system.totalLifetimeEnergyKWh.toStringAsFixed(0)} kWh',
        AppColors.purple600,
      ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < metrics.length; i += cols) {
      final rowWidgets = <Widget>[];
      for (var j = 0; j < cols && i + j < metrics.length; j++) {
        if (j > 0) rowWidgets.add(const SizedBox(width: 10));
        rowWidgets.add(Expanded(child: _MetricTile(metrics[i + j])));
      }
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(Row(children: rowWidgets));
    }
    return Column(children: rows);
  }
}

class _M {
  final String label, value;
  final Color color;
  const _M(this.label, this.value, this.color);
}

class _MetricTile extends StatelessWidget {
  final _M m;
  const _MetricTile(this.m);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: m.color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: m.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m.label,
            style: const TextStyle(
              fontSize: 9,
              color: AppColors.slate500,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            m.value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: m.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EfficiencyRing extends StatelessWidget {
  final double efficiency;
  const _EfficiencyRing({required this.efficiency});

  @override
  Widget build(BuildContext context) {
    final pct = (efficiency / 100).clamp(0.0, 1.0);
    final color = efficiency >= 90
        ? AppColors.neonGreen
        : efficiency >= 70
        ? AppColors.amber
        : AppColors.red400;

    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 90,
            height: 90,
            child: CircularProgressIndicator(
              value: pct,
              strokeWidth: 8,
              backgroundColor: AppColors.dark600,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                efficiency.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Text(
                '%',
                style: TextStyle(fontSize: 10, color: AppColors.slate500),
              ),
              const Text(
                'η',
                style: TextStyle(fontSize: 9, color: AppColors.slate600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
