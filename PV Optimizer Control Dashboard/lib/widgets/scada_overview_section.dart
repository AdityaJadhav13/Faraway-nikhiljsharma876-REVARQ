import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/system_event.dart';
import '../models/system_model.dart';

/// Full Industry-4.0 SCADA analytics section.
///
/// Sections rendered (top → bottom):
///   1. KPI summary cards (5 cards)
///   2. Total Power vs Time + Panel Voltages vs Time
///   3. Current per Panel vs Time + Efficiency vs Time
///   4. Panel Power Bar chart + Animated Topology Diagram
///   5. Temperature Heatmap + Optimization Explanation Panel
///   6. Shade Detection + Topology Switch History
class ScadaOverviewSection extends StatelessWidget {
  final SystemModel system;
  final List<SystemModel> history;
  final List<SystemEvent> events;

  const ScadaOverviewSection({
    super.key,
    required this.system,
    required this.history,
    required this.events,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    final totalPowerW = system.panels.fold<double>(
      0.0,
      (sum, p) => sum + p.voltage * p.current,
    );
    final avgVoltage = system.panels.isEmpty
        ? 0.0
        : system.panels.fold<double>(0.0, (sum, p) => sum + p.voltage) /
              system.panels.length;
    final activeCount = system.panels.where((p) => p.isOn).length;
    final modeLabel = system.mode == AppConstants.modeAuto
        ? 'AUTO OPTIMIZATION'
        : 'MANUAL CONTROL';
    final topologyLabel = _formatTopology(system.topology, system.panels);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── 1. KPI Summary Cards ──────────────────────────────────────────
        _summaryGrid(
          isWide: isWide,
          items: [
            _SummaryItem(
              'TOTAL ARRAY POWER',
              '${totalPowerW.toStringAsFixed(3)} W',
              AppColors.amber,
              Icons.bolt,
            ),
            _SummaryItem(
              'AVG PANEL VOLTAGE',
              '${avgVoltage.toStringAsFixed(2)} V',
              AppColors.cyan400,
              Icons.speed,
            ),
            _SummaryItem(
              'ACTIVE PANELS',
              '$activeCount / ${system.panels.length}',
              AppColors.neonGreen,
              Icons.grid_view_rounded,
            ),
            _SummaryItem('MODE', modeLabel, AppColors.blue300, Icons.tune),
            _SummaryItem(
              'TOPOLOGY',
              topologyLabel,
              AppColors.purple600,
              Icons.hub_outlined,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── 2–6. Charts and panels ────────────────────────────────────────
        if (isWide)
          _wideLayout()
        else
          _mobileLayout(),
      ],
    );
  }

  // ── Wide (tablet/desktop) layout ─────────────────────────────────────────

  Widget _wideLayout() {
    return Column(
      children: [
        // Row: Live metric strip
        _PowerMetricStrip(system: system, history: history, isWide: true),
        const SizedBox(height: 12),

        // Row 2: Power + Voltages
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _card(
                title: 'TOTAL POWER VS TIME',
                icon: Icons.show_chart,
                child: _TotalPowerChart(history: history),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: _card(
                title: 'PANEL VOLTAGES VS TIME',
                icon: Icons.multiline_chart,
                child: _PanelVoltageChart(history: history),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Row 3: Current + Efficiency
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _card(
                title: 'PANEL CURRENT VS TIME',
                icon: Icons.electric_bolt,
                child: _PanelCurrentChart(history: history),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: _card(
                title: 'EFFICIENCY VS TIME',
                icon: Icons.speed,
                child: _EfficiencyChart(history: history),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Row 4: Bar Chart + Topology Diagram
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: _card(
                title: 'PANEL POWER COMPARISON',
                icon: Icons.bar_chart,
                child: _PanelPowerBarChart(system: system),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: _card(
                title: 'TOPOLOGY VISUALIZATION',
                icon: Icons.hub_outlined,
                child: _TopologyDiagram(system: system),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Row 5: Temp Heatmap + Optimization Explanation
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _card(
                title: 'TEMPERATURE HEATMAP',
                icon: Icons.thermostat,
                child: _TemperatureHeatmap(system: system),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _card(
                title: 'OPTIMIZATION EXPLANATION',
                icon: Icons.auto_fix_high,
                child: _OptimizationExplanationCard(
                  system: system,
                  events: events,
                  history: history,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Row 6: Shade Detection + Switch History
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _card(
                title: 'SHADE DETECTION',
                icon: Icons.wb_cloudy_outlined,
                child: _ShadeDetectionCard(system: system),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _card(
                title: 'TOPOLOGY SWITCH HISTORY',
                icon: Icons.timeline,
                child: _SwitchHistoryCard(events: events),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Mobile (stacked) layout ───────────────────────────────────────────────

  Widget _mobileLayout() {
    return Column(
      children: [
        // Live metric strip
        _PowerMetricStrip(system: system, history: history, isWide: false),
        const SizedBox(height: 12),

        _card(
          title: 'TOTAL POWER VS TIME',
          icon: Icons.show_chart,
          child: _TotalPowerChart(history: history),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'PANEL VOLTAGES VS TIME',
          icon: Icons.multiline_chart,
          child: _PanelVoltageChart(history: history),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'PANEL CURRENT VS TIME',
          icon: Icons.electric_bolt,
          child: _PanelCurrentChart(history: history),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'EFFICIENCY VS TIME',
          icon: Icons.speed,
          child: _EfficiencyChart(history: history),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'PANEL POWER COMPARISON',
          icon: Icons.bar_chart,
          child: _PanelPowerBarChart(system: system),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'TOPOLOGY VISUALIZATION',
          icon: Icons.hub_outlined,
          child: _TopologyDiagram(system: system),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'TEMPERATURE HEATMAP',
          icon: Icons.thermostat,
          child: _TemperatureHeatmap(system: system),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'OPTIMIZATION EXPLANATION',
          icon: Icons.auto_fix_high,
          child: _OptimizationExplanationCard(
            system: system,
            events: events,
            history: history,
          ),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'SHADE DETECTION',
          icon: Icons.wb_cloudy_outlined,
          child: _ShadeDetectionCard(system: system),
        ),
        const SizedBox(height: 12),
        _card(
          title: 'TOPOLOGY SWITCH HISTORY',
          icon: Icons.timeline,
          child: _SwitchHistoryCard(events: events),
        ),
      ],
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _summaryGrid({
    required bool isWide,
    required List<_SummaryItem> items,
  }) {
    final cols = isWide ? 5 : 2;
    final rows = <Widget>[];

    for (var i = 0; i < items.length; i += cols) {
      final row = <Widget>[];
      final slice = items.skip(i).take(cols).toList();
      for (var j = 0; j < slice.length; j++) {
        if (j > 0) row.add(const SizedBox(width: 12));
        row.add(Expanded(child: _SummaryCard(item: slice[j])));
      }
      for (var j = slice.length; j < cols; j++) {
        if (row.isNotEmpty) row.add(const SizedBox(width: 12));
        row.add(const Expanded(child: SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 12));
      rows.add(Row(children: row));
    }
    return Column(children: rows);
  }

  Widget _card({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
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
              Icon(icon, size: 15, color: AppColors.slate500),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate500,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  static String _formatTopology(String topology, List panels) {
    final normalized = topology.toLowerCase();
    switch (normalized) {
      case AppConstants.topologySeries:
        return 'SERIES';
      case AppConstants.topologyParallel:
        return 'PARALLEL';
      case AppConstants.topologyBypass:
        return 'BYPASS';
      case AppConstants.topologyHybrid:
        return panels.length == 6 ? '3S2P' : 'HYBRID';
      default:
        return topology.toUpperCase();
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Summary Card
// ─────────────────────────────────────────────────────────────────────────────

class _SummaryItem {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _SummaryItem(this.label, this.value, this.color, this.icon);
}

class _SummaryCard extends StatelessWidget {
  final _SummaryItem item;
  const _SummaryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: item.color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, size: 18, color: item.color),
          const SizedBox(height: 12),
          Text(
            item.label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.slate500,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              item.value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: item.color,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Power Metric Strip  (Total V · Total I · Avg V · Avg I)
// ─────────────────────────────────────────────────────────────────────────────

class _PowerMetricStrip extends StatelessWidget {
  final SystemModel system;
  final List<SystemModel> history;
  final bool isWide;

  const _PowerMetricStrip({
    required this.system,
    required this.history,
    required this.isWide,
  });

  static double _trendPct(List<double> data) {
    if (data.length < 2) return 0.0;
    final old = data.first;
    final now = data.last;
    if (old == 0) return 0.0;
    return ((now - old) / old) * 100;
  }

  @override
  Widget build(BuildContext context) {
    // ── Sparkline series from history ──────────────────────────────────────
    final totalVSpark = history
        .map((s) => s.panels.fold<double>(0, (a, p) => a + p.voltage))
        .toList();
    final totalISpark = history
        .map((s) =>
            s.panels.fold<double>(0, (a, p) => a + p.current) * 1000)
        .toList();
    final avgVSpark = history
        .map((s) => s.panels.isEmpty
            ? 0.0
            : s.panels.fold<double>(0, (a, p) => a + p.voltage) /
                s.panels.length)
        .toList();
    final avgISpark = history
        .map((s) => s.panels.isEmpty
            ? 0.0
            : s.panels.fold<double>(0, (a, p) => a + p.current) /
                s.panels.length *
                1000)
        .toList();

    // ── Live snapshot values ───────────────────────────────────────────────
    final totalV =
        system.panels.fold<double>(0, (a, p) => a + p.voltage);
    final totalImA =
        system.panels.fold<double>(0, (a, p) => a + p.current) * 1000;
    final avgV = system.panels.isEmpty
        ? 0.0
        : totalV / system.panels.length;
    final avgImA = system.panels.isEmpty
        ? 0.0
        : totalImA / system.panels.length;

    final cards = [
      _LiveMetricCard(
        icon: Icons.bolt,
        label: 'TOTAL VOLTAGE',
        value: totalV.toStringAsFixed(2),
        unit: 'V',
        accent: AppColors.neonGreen,
        trend: _trendPct(totalVSpark),
        sparkData: totalVSpark,
      ),
      _LiveMetricCard(
        icon: Icons.waves,
        label: 'TOTAL CURRENT',
        value: totalImA.toStringAsFixed(0),
        unit: 'mA',
        accent: AppColors.cyan400,
        trend: _trendPct(totalISpark),
        sparkData: totalISpark,
      ),
      _LiveMetricCard(
        icon: Icons.speed,
        label: 'AVG VOLTAGE',
        value: avgV.toStringAsFixed(2),
        unit: 'V',
        accent: AppColors.amber,
        trend: _trendPct(avgVSpark),
        sparkData: avgVSpark,
      ),
      _LiveMetricCard(
        icon: Icons.electric_meter,
        label: 'AVG CURRENT',
        value: avgImA.toStringAsFixed(1),
        unit: 'mA',
        accent: AppColors.purple600,
        trend: _trendPct(avgISpark),
        sparkData: avgISpark,
      ),
    ];

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: cards[i]),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 10),
          Expanded(child: cards[1]),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: cards[2]),
          const SizedBox(width: 10),
          Expanded(child: cards[3]),
        ]),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Live Metric Card
// ─────────────────────────────────────────────────────────────────────────────

class _LiveMetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color accent;
  final double trend; // % change over history window
  final List<double> sparkData;

  const _LiveMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.accent,
    required this.trend,
    required this.sparkData,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = trend > 0.4;
    final isDown = trend < -0.4;
    final trendColor =
        isUp ? AppColors.neonGreen : isDown ? AppColors.red400 : AppColors.slate500;
    final trendIcon =
        isUp ? Icons.arrow_upward_rounded : isDown ? Icons.arrow_downward_rounded : Icons.remove;
    final trendText = trend.abs() < 0.1
        ? 'stable'
        : '${trend > 0 ? '+' : ''}${trend.toStringAsFixed(1)}%';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.3), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.07),
            blurRadius: 18,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: icon pill + label + live dot ────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 13, color: accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate500,
                    letterSpacing: 0.85,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Live pulse dot
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.6),
                      blurRadius: 5,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Main value ────────────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: accent,
                      height: 1,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Trend badge ───────────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: trendColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: trendColor.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(trendIcon, size: 10, color: trendColor),
                    const SizedBox(width: 3),
                    Text(
                      trendText,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: trendColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '60 s',
                style: const TextStyle(fontSize: 9, color: AppColors.slate600),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Divider ───────────────────────────────────────────────────────
          Container(height: 1, color: AppColors.dark600),

          const SizedBox(height: 10),

          // ── Sparkline ─────────────────────────────────────────────────────
          SizedBox(
            height: 46,
            child: sparkData.length > 3
                ? _Sparkline(data: sparkData, color: accent)
                : Center(
                    child: Text(
                      'collecting…',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slate600,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sparkline (no axes, no labels — just the curve + gradient fill)
// ─────────────────────────────────────────────────────────────────────────────

class _Sparkline extends StatelessWidget {
  final List<double> data;
  final Color color;

  const _Sparkline({required this.data, required this.color});

  @override
  Widget build(BuildContext context) {
    final minY = data.reduce(math.min);
    final maxY = data.reduce(math.max);
    final range = maxY - minY;
    final pad = range < 0.0001 ? 0.1 : range * 0.15;
    final spots = List.generate(
      data.length,
      (i) => FlSpot(i.toDouble(), data[i]),
    );

    return LineChart(
      LineChartData(
        minY: minY - pad,
        maxY: maxY + pad,
        clipData: const FlClipData.all(),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: color,
            barWidth: 1.8,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.28),
                  color.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Total Power Chart
// ─────────────────────────────────────────────────────────────────────────────

class _TotalPowerChart extends StatelessWidget {
  final List<SystemModel> history;
  const _TotalPowerChart({required this.history});

  @override
  Widget build(BuildContext context) {
    final samples = history.isEmpty
        ? <double>[0]
        : history
              .map(
                (s) => s.panels.fold<double>(
                  0.0,
                  (sum, p) => sum + p.voltage * p.current,
                ),
              )
              .toList();

    final maxY = (samples.reduce((a, b) => a > b ? a : b) * 1.3).clamp(
      0.5,
      20.0,
    );
    final spots = List.generate(
      samples.length,
      (i) => FlSpot(i.toDouble(), samples[i]),
    );

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: AppColors.dark600, strokeWidth: 1),
            drawVerticalLine: false,
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              left: BorderSide(color: AppColors.dark600),
              bottom: BorderSide(color: AppColors.dark600),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 46,
                interval: maxY / 4,
                getTitlesWidget: (value, _) => Text(
                  '${value.toStringAsFixed(2)}W',
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.slate500,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: samples.length > 10 ? 10 : 5,
                getTitlesWidget: (value, _) {
                  final secondsAgo = samples.length - 1 - value.toInt();
                  return Text(
                    '-${secondsAgo}s',
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.slate500,
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.amber,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.amber.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Panel Voltage Chart (multi-line)
// ─────────────────────────────────────────────────────────────────────────────

class _PanelVoltageChart extends StatelessWidget {
  final List<SystemModel> history;
  const _PanelVoltageChart({required this.history});

  static const _palette = [
    AppColors.neonGreen,
    AppColors.cyan400,
    AppColors.amber,
    AppColors.blue300,
    AppColors.purple600,
    AppColors.red400,
  ];

  @override
  Widget build(BuildContext context) {
    final panelIds = history.isEmpty
        ? <int>[]
        : history.last.panels.map((p) => p.id).toList();
    final maxV = history.isEmpty
        ? 12.0
        : history
              .expand((s) => s.panels.map((p) => p.voltage))
              .fold<double>(0.0, (a, b) => a > b ? a : b)
              .clamp(2.0, 14.0);

    return SizedBox(
      height: 200,
      child: Column(
        children: [
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxV * 1.15,
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: AppColors.dark600, strokeWidth: 1),
                  drawVerticalLine: false,
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    left: BorderSide(color: AppColors.dark600),
                    bottom: BorderSide(color: AppColors.dark600),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      interval: maxV * 1.15 / 4,
                      getTitlesWidget: (v, _) => Text(
                        v.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.slate500,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: List.generate(panelIds.length, (index) {
                  final id = panelIds[index];
                  final spots = List.generate(history.length, (si) {
                    final panel = history[si].panels.firstWhere(
                      (p) => p.id == id,
                      orElse: () => history[si].panels.first,
                    );
                    return FlSpot(si.toDouble(), panel.voltage);
                  });
                  return LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: _palette[index % _palette.length],
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: List.generate(panelIds.length, (index) {
              final color = _palette[index % _palette.length];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 10, height: 10, color: color),
                  const SizedBox(width: 5),
                  Text(
                    'PV${panelIds[index]}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.slate400,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Panel Current Chart (multi-line)
// ─────────────────────────────────────────────────────────────────────────────

class _PanelCurrentChart extends StatelessWidget {
  final List<SystemModel> history;
  const _PanelCurrentChart({required this.history});

  static const _palette = [
    AppColors.neonGreen,
    AppColors.cyan400,
    AppColors.amber,
    AppColors.blue300,
    AppColors.purple600,
    AppColors.red400,
  ];

  @override
  Widget build(BuildContext context) {
    final panelIds = history.isEmpty
        ? <int>[]
        : history.last.panels.map((p) => p.id).toList();
    final maxA = history.isEmpty
        ? 0.15
        : history
              .expand((s) => s.panels.map((p) => p.current))
              .fold<double>(0.0, (a, b) => a > b ? a : b)
              .clamp(0.02, 0.5);

    return SizedBox(
      height: 200,
      child: Column(
        children: [
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxA * 1.25,
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (_) =>
                      const FlLine(color: AppColors.dark600, strokeWidth: 1),
                  drawVerticalLine: false,
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    left: BorderSide(color: AppColors.dark600),
                    bottom: BorderSide(color: AppColors.dark600),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 46,
                      interval: maxA * 1.25 / 4,
                      getTitlesWidget: (v, _) => Text(
                        '${(v * 1000).toStringAsFixed(0)}mA',
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppColors.slate500,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: List.generate(panelIds.length, (index) {
                  final id = panelIds[index];
                  final spots = List.generate(history.length, (si) {
                    final panel = history[si].panels.firstWhere(
                      (p) => p.id == id,
                      orElse: () => history[si].panels.first,
                    );
                    return FlSpot(si.toDouble(), panel.current);
                  });
                  return LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: _palette[index % _palette.length],
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: List.generate(panelIds.length, (index) {
              final color = _palette[index % _palette.length];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 10, height: 10, color: color),
                  const SizedBox(width: 5),
                  Text(
                    'PV${panelIds[index]}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.slate400,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Efficiency Chart
// ─────────────────────────────────────────────────────────────────────────────

class _EfficiencyChart extends StatelessWidget {
  final List<SystemModel> history;
  const _EfficiencyChart({required this.history});

  /// efficiency = current_total_power / maximum_expected_power
  /// maximum_expected_power = active_panels × panel_rated_power
  double _efficiency(SystemModel s) {
    if (s.panels.isEmpty) return 0.0;
    final activePanels = s.panels.where((p) => p.isOn).toList();
    if (activePanels.isEmpty) return 0.0;
    final currentPower = activePanels.fold<double>(
      0.0,
      (sum, p) => sum + p.voltage * p.current,
    );
    final maxExpected =
        activePanels.length * AppConstants.panelRatedPowerW;
    return (currentPower / maxExpected * 100).clamp(0.0, 120.0);
  }

  @override
  Widget build(BuildContext context) {
    final samples = history.isEmpty
        ? <double>[0]
        : history.map(_efficiency).toList();

    final spots = List.generate(
      samples.length,
      (i) => FlSpot(i.toDouble(), samples[i]),
    );

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 120,
          gridData: FlGridData(
            show: true,
            getDrawingHorizontalLine: (value) {
              if (value == 100) {
                return const FlLine(color: AppColors.neonGreen, strokeWidth: 1);
              }
              return const FlLine(color: AppColors.dark600, strokeWidth: 1);
            },
            drawVerticalLine: false,
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              left: BorderSide(color: AppColors.dark600),
              bottom: BorderSide(color: AppColors.dark600),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: 30,
                getTitlesWidget: (v, _) => Text(
                  '${v.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.slate500,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: samples.length > 10 ? 10 : 5,
                getTitlesWidget: (value, _) {
                  final secondsAgo = samples.length - 1 - value.toInt();
                  return Text(
                    '-${secondsAgo}s',
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.slate500,
                    ),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppColors.neonGreen,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.neonGreen.withValues(alpha: 0.10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Panel Power Bar Chart
// ─────────────────────────────────────────────────────────────────────────────

class _PanelPowerBarChart extends StatelessWidget {
  final SystemModel system;
  const _PanelPowerBarChart({required this.system});

  @override
  Widget build(BuildContext context) {
    final powers = system.panels.map((p) => p.voltage * p.current).toList();
    final maxPower =
        powers.isEmpty ? 1.0 : powers.reduce((a, b) => a > b ? a : b);
    final maxY = (maxPower * 1.3).clamp(0.1, 5.0);

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: AppColors.dark600, strokeWidth: 1),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              left: BorderSide(color: AppColors.dark600),
              bottom: BorderSide(color: AppColors.dark600),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 46,
                interval: maxY / 4,
                getTitlesWidget: (v, _) => Text(
                  '${(v * 1000).toStringAsFixed(0)}mW',
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.slate500,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final index = value.toInt();
                  if (index < 0 || index >= system.panels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'PV${system.panels[index].id}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slate500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(system.panels.length, (index) {
            final panel = system.panels[index];
            final power = panel.voltage * panel.current;
            final isShaded =
                panel.voltage < AppConstants.shadedVoltageThreshold;
            final color = switch (panel.operationalStatus) {
              AppConstants.panelShaded => AppColors.amber,
              AppConstants.panelBypassed => AppColors.slate500,
              AppConstants.panelFault => AppColors.red400,
              _ => isShaded ? AppColors.amber : AppColors.neonGreen,
            };
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: power,
                  width: 20,
                  borderRadius: BorderRadius.circular(4),
                  color: color,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Topology Visualization Diagram
// ─────────────────────────────────────────────────────────────────────────────

class _TopologyDiagram extends StatelessWidget {
  final SystemModel system;
  const _TopologyDiagram({required this.system});

  @override
  Widget build(BuildContext context) {
    final topology = system.topology.toLowerCase();
    final panels = system.panels;

    return Column(
      children: [
        _topologyBadge(topology),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: CustomPaint(
            size: const Size(double.infinity, 180),
            painter: _TopologyPainter(
              topology: topology,
              panels: panels,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _legend(topology),
      ],
    );
  }

  Widget _topologyBadge(String topology) {
    final label = switch (topology) {
      AppConstants.topologyBypass => '⚡ BYPASS — Shaded panel bypassed',
      AppConstants.topologyParallel => '⚡ PARALLEL — All panels in parallel',
      AppConstants.topologySeries => '⚡ SERIES — All panels in series',
      _ => '⚡ 3S2P — Two strings in parallel',
    };
    final color = switch (topology) {
      AppConstants.topologyBypass => AppColors.amber,
      AppConstants.topologyParallel => AppColors.blue300,
      AppConstants.topologySeries => AppColors.cyan400,
      _ => AppColors.neonGreen,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _legend(String topology) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        _legendDot(AppColors.neonGreen, 'ACTIVE'),
        _legendDot(AppColors.amber, 'SHADED'),
        _legendDot(AppColors.slate500, 'BYPASSED'),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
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
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.slate400),
        ),
      ],
    );
  }
}

class _TopologyPainter extends CustomPainter {
  final String topology;
  final List panels;

  _TopologyPainter({required this.topology, required this.panels});

  @override
  void paint(Canvas canvas, Size size) {
    if (panels.length < 6) {
      _drawWaitingText(canvas, size);
      return;
    }

    switch (topology) {
      case AppConstants.topologyHybrid:
        _draw3S2P(canvas, size);
      case AppConstants.topologyBypass:
        _drawBypass(canvas, size);
      case AppConstants.topologyParallel:
        _drawParallel(canvas, size);
      case AppConstants.topologySeries:
        _drawSeries(canvas, size);
      default:
        _draw3S2P(canvas, size);
    }
  }

  void _drawWaitingText(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: const TextSpan(
        text: 'Waiting for panel data…',
        style: TextStyle(color: AppColors.slate500, fontSize: 13),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        (size.height - tp.height) / 2,
      ),
    );
  }

  // ── Panel box helper ──────────────────────────────────────────────────────

  Color _panelColor(int index) {
    if (index >= panels.length) return AppColors.slate500;
    final panel = panels[index];
    final status = panel.operationalStatus as String;
    final voltage = panel.voltage as double;
    if (status == AppConstants.panelBypassed) return AppColors.slate500;
    if (voltage < AppConstants.shadedVoltageThreshold) return AppColors.amber;
    return AppColors.neonGreen;
  }

  void _drawPanelBox(Canvas canvas, Offset center, int panelIndex,
      {double w = 44, double h = 32}) {
    final color = _panelColor(panelIndex);
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: w, height: h),
      const Radius.circular(6),
    );

    // Glow effect based on power — brighter = more power
    final power = panelIndex < panels.length
        ? (panels[panelIndex].voltage as double) *
              (panels[panelIndex].current as double)
        : 0.0;
    final glowAlpha = (power / AppConstants.panelRatedPowerW).clamp(0.0, 1.0);

    if (color != AppColors.slate500) {
      canvas.drawRRect(
        rect.inflate(3),
        Paint()
          ..color = color.withValues(alpha: glowAlpha * 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    canvas.drawRRect(
      rect,
      Paint()
        ..color = AppColors.dark700
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = color.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final label = panelIndex < panels.length
        ? 'PV${panels[panelIndex].id}'
        : 'PV${panelIndex + 1}';
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(
      canvas,
      center - Offset(tp.width / 2, tp.height / 2),
    );
  }

  void _drawWire(Canvas canvas, Offset from, Offset to, Color color) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  // ── 3S2P ─────────────────────────────────────────────────────────────────

  void _draw3S2P(Canvas canvas, Size size) {
    // String 1: PV1 — PV2 — PV3 (top row)
    // String 2: PV4 — PV5 — PV6 (bottom row)
    // Parallel bus on right side

    const boxW = 44.0;
    const boxH = 28.0;
    const hGap = 18.0;
    const vGap = 48.0;

    final totalW = 3 * boxW + 2 * hGap;
    final startX = (size.width - totalW) / 2;
    final row1Y = size.height / 2 - vGap / 2;
    final row2Y = size.height / 2 + vGap / 2;

    final positions1 = List.generate(
      3,
      (i) => Offset(startX + i * (boxW + hGap) + boxW / 2, row1Y),
    );
    final positions2 = List.generate(
      3,
      (i) => Offset(startX + i * (boxW + hGap) + boxW / 2, row2Y),
    );

    // Series wires — string 1
    for (var i = 0; i < 2; i++) {
      _drawWire(
        canvas,
        positions1[i] + Offset(boxW / 2, 0),
        positions1[i + 1] - Offset(boxW / 2, 0),
        AppColors.neonGreen.withValues(alpha: 0.7),
      );
    }
    // Series wires — string 2
    for (var i = 0; i < 2; i++) {
      _drawWire(
        canvas,
        positions2[i] + Offset(boxW / 2, 0),
        positions2[i + 1] - Offset(boxW / 2, 0),
        AppColors.neonGreen.withValues(alpha: 0.7),
      );
    }

    // Parallel bus (vertical line between last panel of each string)
    final busX = positions1[2].dx;
    _drawWire(
      canvas,
      Offset(busX + boxW / 2 + 8, row1Y),
      Offset(busX + boxW / 2 + 8, row2Y),
      AppColors.cyan400.withValues(alpha: 0.8),
    );
    // Horizontal connectors to bus
    _drawWire(
      canvas,
      positions1[2] + Offset(boxW / 2, 0),
      Offset(busX + boxW / 2 + 8, row1Y),
      AppColors.cyan400.withValues(alpha: 0.8),
    );
    _drawWire(
      canvas,
      positions2[2] + Offset(boxW / 2, 0),
      Offset(busX + boxW / 2 + 8, row2Y),
      AppColors.cyan400.withValues(alpha: 0.8),
    );

    // Draw panel boxes
    for (var i = 0; i < 3; i++) {
      _drawPanelBox(canvas, positions1[i], i, w: boxW, h: boxH);
      _drawPanelBox(canvas, positions2[i], i + 3, w: boxW, h: boxH);
    }
  }

  // ── BYPASS ────────────────────────────────────────────────────────────────

  void _drawBypass(Canvas canvas, Size size) {
    // Find the bypassed (shaded) panel index
    int bypassedIdx = -1;
    for (var i = 0; i < panels.length; i++) {
      if ((panels[i].voltage as double) < AppConstants.shadedVoltageThreshold) {
        bypassedIdx = i;
        break;
      }
    }

    const boxW = 38.0;
    const boxH = 26.0;
    const hGap = 14.0;
    final totalW = 6 * boxW + 5 * hGap;
    final startX = (size.width - totalW) / 2;
    final mainY = size.height * 0.38;
    final bypassY = size.height * 0.72;

    final positions = List.generate(
      6,
      (i) => Offset(startX + i * (boxW + hGap) + boxW / 2, mainY),
    );

    // Main series wire — draw around bypassed panel
    for (var i = 0; i < 5; i++) {
      if (i == bypassedIdx && bypassedIdx >= 0) continue;
      final nextI = i + 1;
      if (nextI == bypassedIdx && bypassedIdx >= 0) {
        // Wire skips from i to i+2
        if (nextI + 1 < 6) {
          _drawWire(
            canvas,
            positions[i] + Offset(boxW / 2, 0),
            positions[nextI + 1] - Offset(boxW / 2, 0),
            AppColors.cyan400.withValues(alpha: 0.8),
          );
        }
      } else if (i != bypassedIdx) {
        _drawWire(
          canvas,
          positions[i] + Offset(boxW / 2, 0),
          positions[i + 1] - Offset(boxW / 2, 0),
          AppColors.neonGreen.withValues(alpha: 0.7),
        );
      }
    }

    // Show bypassed panel below with an X
    if (bypassedIdx >= 0) {
      final bypassCenter = Offset(positions[bypassedIdx].dx, bypassY);
      // Dashed drop line
      _drawDashedLine(
        canvas,
        positions[bypassedIdx] + Offset(0, boxH / 2),
        bypassCenter - Offset(0, boxH / 2),
        AppColors.slate600,
      );
      _drawPanelBox(canvas, bypassCenter, bypassedIdx, w: boxW, h: boxH);
      // X mark
      const xSize = 7.0;
      canvas.drawLine(
        bypassCenter - const Offset(xSize, xSize),
        bypassCenter + const Offset(xSize, xSize),
        Paint()
          ..color = AppColors.red400
          ..strokeWidth = 2,
      );
      canvas.drawLine(
        bypassCenter + Offset(-xSize, xSize),
        bypassCenter + Offset(xSize, -xSize),
        Paint()
          ..color = AppColors.red400
          ..strokeWidth = 2,
      );
    }

    // Draw active panel boxes
    for (var i = 0; i < 6; i++) {
      if (i == bypassedIdx) continue;
      _drawPanelBox(canvas, positions[i], i, w: boxW, h: boxH);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset from, Offset to, Color color) {
    const dashLen = 5.0;
    const gapLen = 4.0;
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    final nx = dx / dist;
    final ny = dy / dist;
    var drawn = 0.0;
    var drawing = true;
    while (drawn < dist) {
      final segLen = math.min(drawing ? dashLen : gapLen, dist - drawn);
      if (drawing) {
        canvas.drawLine(
          Offset(from.dx + nx * drawn, from.dy + ny * drawn),
          Offset(from.dx + nx * (drawn + segLen), from.dy + ny * (drawn + segLen)),
          Paint()
            ..color = color
            ..strokeWidth = 1.5,
        );
      }
      drawn += segLen;
      drawing = !drawing;
    }
  }

  // ── PARALLEL ──────────────────────────────────────────────────────────────

  void _drawParallel(Canvas canvas, Size size) {
    const boxW = 38.0;
    const boxH = 24.0;
    const vGap = 10.0;
    final totalH = 3 * boxH * 2 + 5 * vGap;
    final startY = (size.height - totalH) / 2;

    // Two columns, 3 rows
    final col1X = size.width * 0.3;
    final col2X = size.width * 0.7;
    final busX1 = col1X - boxW / 2 - 12;
    final busX2 = col2X + boxW / 2 + 12;

    final positions = <Offset>[];
    for (var r = 0; r < 3; r++) {
      final y = startY + r * (boxH + vGap) + boxH / 2;
      positions.add(Offset(col1X, y));
      positions.add(Offset(col2X, y));
    }

    // Parallel bus lines
    _drawWire(
      canvas,
      Offset(busX1, startY),
      Offset(busX1, startY + totalH - boxH),
      AppColors.blue300.withValues(alpha: 0.8),
    );
    _drawWire(
      canvas,
      Offset(busX2, startY),
      Offset(busX2, startY + totalH - boxH),
      AppColors.blue300.withValues(alpha: 0.8),
    );

    // Horizontal connectors
    for (var i = 0; i < positions.length; i++) {
      final isLeft = i.isEven;
      final busX = isLeft ? busX1 : busX2;
      final panelEdge = isLeft
          ? positions[i] - Offset(boxW / 2, 0)
          : positions[i] + Offset(boxW / 2, 0);
      _drawWire(
        canvas,
        Offset(busX, positions[i].dy),
        panelEdge,
        AppColors.blue300.withValues(alpha: 0.6),
      );
    }

    // Panel boxes
    for (var i = 0; i < positions.length && i < 6; i++) {
      _drawPanelBox(canvas, positions[i], i, w: boxW, h: boxH);
    }
  }

  // ── SERIES ────────────────────────────────────────────────────────────────

  void _drawSeries(Canvas canvas, Size size) {
    const boxW = 38.0;
    const boxH = 26.0;
    const hGap = 12.0;
    final totalW = 6 * boxW + 5 * hGap;
    final startX = (size.width - totalW) / 2;
    final y = size.height / 2;

    final positions = List.generate(
      6,
      (i) => Offset(startX + i * (boxW + hGap) + boxW / 2, y),
    );

    for (var i = 0; i < 5; i++) {
      _drawWire(
        canvas,
        positions[i] + Offset(boxW / 2, 0),
        positions[i + 1] - Offset(boxW / 2, 0),
        AppColors.neonGreen.withValues(alpha: 0.7),
      );
    }

    for (var i = 0; i < 6; i++) {
      _drawPanelBox(canvas, positions[i], i, w: boxW, h: boxH);
    }
  }

  @override
  bool shouldRepaint(_TopologyPainter oldDelegate) =>
      oldDelegate.topology != topology || oldDelegate.panels != panels;
}

// ─────────────────────────────────────────────────────────────────────────────
// Temperature Heatmap
// ─────────────────────────────────────────────────────────────────────────────

class _TemperatureHeatmap extends StatelessWidget {
  final SystemModel system;
  const _TemperatureHeatmap({required this.system});

  Color _tempColor(double temp) {
    if (temp < 35) return AppColors.cyan400;
    if (temp < 40) return AppColors.neonGreen;
    if (temp < 45) return AppColors.amber;
    if (temp < 50) return const Color(0xFFFF8C00); // orange
    return AppColors.red400;
  }

  String _tempLabel(double temp) {
    if (temp < 35) return 'COOL';
    if (temp < 40) return 'NORMAL';
    if (temp < 45) return 'WARM';
    if (temp < 50) return 'HOT';
    return 'HOTSPOT';
  }

  @override
  Widget build(BuildContext context) {
    if (system.panels.isEmpty) {
      return const Text(
        'No panel data available.',
        style: TextStyle(fontSize: 12, color: AppColors.slate400),
      );
    }

    final isWide = MediaQuery.of(context).size.width >= 768;
    final cols = isWide ? 3 : 2;

    final grid = <Widget>[];
    final panelList = system.panels;

    for (var i = 0; i < panelList.length; i += cols) {
      final rowWidgets = <Widget>[];
      for (var j = 0; j < cols && i + j < panelList.length; j++) {
        if (j > 0) rowWidgets.add(const SizedBox(width: 8));
        final panel = panelList[i + j];
        final color = _tempColor(panel.temperature);
        final label = _tempLabel(panel.temperature);
        rowWidgets.add(
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        panel.name,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.5),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${panel.temperature.toStringAsFixed(1)}°C',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: color,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      // Pad last row
      for (var k = rowWidgets.length ~/ 2; k < cols && k > 0; k++) {
        rowWidgets.add(const SizedBox(width: 8));
        rowWidgets.add(const Expanded(child: SizedBox()));
      }
      if (grid.isNotEmpty) grid.add(const SizedBox(height: 8));
      grid.add(Row(children: rowWidgets));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...grid,
        const SizedBox(height: 12),
        // Legend
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            _legendEntry(AppColors.cyan400, '< 35°C  COOL'),
            _legendEntry(AppColors.neonGreen, '35–40°C  NORMAL'),
            _legendEntry(AppColors.amber, '40–45°C  WARM'),
            _legendEntry(const Color(0xFFFF8C00), '45–50°C  HOT'),
            _legendEntry(AppColors.red400, '> 50°C  HOTSPOT'),
          ],
        ),
      ],
    );
  }

  Widget _legendEntry(Color color, String label) {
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
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.slate400),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Optimization Explanation Panel
// ─────────────────────────────────────────────────────────────────────────────

class _OptimizationExplanationCard extends StatelessWidget {
  final SystemModel system;
  final List<SystemEvent> events;
  final List<SystemModel> history;

  const _OptimizationExplanationCard({
    required this.system,
    required this.events,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final shadedPanels = system.panels
        .where((p) => p.voltage < AppConstants.shadedVoltageThreshold)
        .toList();
    final bypassedPanels = system.panels
        .where((p) => p.operationalStatus == AppConstants.panelBypassed)
        .toList();

    final topology = system.topology.toLowerCase();
    final topologyLabel = switch (topology) {
      AppConstants.topologyBypass => '3S2P → BYPASS',
      AppConstants.topologyParallel => '3S2P → PARALLEL',
      AppConstants.topologySeries => '→ SERIES',
      _ => '→ 3S2P',
    };

    // Power metrics
    final currentPowerW = system.panels.fold<double>(
      0,
      (s, p) => s + p.voltage * p.current,
    );

    // Find a topology switch event from the log
    final switchEvent = events.firstWhere(
      (e) =>
          e.title.contains('Topology') ||
          e.title.contains('topology') ||
          e.title.contains('SHADED') ||
          e.title.contains('shaded'),
      orElse: () => events.isNotEmpty ? events.first : _noEvent(),
    );

    // Estimated power before optimization — look at earliest history
    final prevPowerW = history.length > 3
        ? history[history.length - math.min(10, history.length)].panels.fold<
                double>(0, (s, p) => s + p.voltage * p.current)
        : currentPowerW * 0.7;

    final improved = currentPowerW > prevPowerW + 0.01;

    if (shadedPanels.isEmpty && bypassedPanels.isEmpty) {
      return _nominalState(currentPowerW, topology);
    }

    return _optimizingState(
      shadedPanels: shadedPanels,
      bypassedPanels: bypassedPanels,
      topologyLabel: topologyLabel,
      currentPowerW: currentPowerW,
      prevPowerW: prevPowerW,
      improved: improved,
      switchEvent: switchEvent,
    );
  }

  SystemEvent _noEvent() => SystemEvent(
    id: 'none',
    timestamp: DateTime.now(),
    severity: EventSeverity.info,
    title: 'System initialising…',
  );

  Widget _nominalState(double powerW, String topology) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _statusRow(
          Icons.check_circle_outline,
          AppColors.neonGreen,
          'ALL PANELS OPERATING NORMALLY',
        ),
        const SizedBox(height: 16),
        _infoBox(
          AppColors.neonGreen,
          'OPTIMAL TOPOLOGY',
          '3S2P configuration active\nTwo strings of 3 panels in parallel\nMaximum power extraction enabled',
        ),
        const SizedBox(height: 12),
        _metric('Current Output', '${(powerW * 1000).toStringAsFixed(1)} mW'),
        const SizedBox(height: 8),
        _metric(
          'Topology',
          topology == AppConstants.topologyHybrid ? '3S2P' : topology.toUpperCase(),
        ),
        const SizedBox(height: 8),
        const Text(
          'No shading detected. System is in optimal 3S2P configuration for maximum power harvest.',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.slate400,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _optimizingState({
    required List shadedPanels,
    required List bypassedPanels,
    required String topologyLabel,
    required double currentPowerW,
    required double prevPowerW,
    required bool improved,
    required SystemEvent switchEvent,
  }) {
    final hh = switchEvent.timestamp.hour.toString().padLeft(2, '0');
    final mm = switchEvent.timestamp.minute.toString().padLeft(2, '0');
    final ss = switchEvent.timestamp.second.toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        _statusRow(
          Icons.auto_fix_high,
          AppColors.amber,
          'OPTIMIZATION EVENT DETECTED',
        ),
        const SizedBox(height: 14),

        // Shaded panels list
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.amber.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.amber.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SHADED PANELS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.amber,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              for (final p in shadedPanels)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${p.name}  –  voltage dropped to ${(p.voltage as double).toStringAsFixed(2)} V',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ),
              if (bypassedPanels.isNotEmpty)
                for (final p in bypassedPanels)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${p.name}  –  BYPASSED by relay',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.slate400,
                      ),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Topology switch
        _infoBox(
          AppColors.cyan400,
          'TOPOLOGY SWITCHED',
          topologyLabel,
        ),
        const SizedBox(height: 12),

        // Power comparison
        Row(
          children: [
            Expanded(
              child: _powerBox(
                'BEFORE',
                '${(prevPowerW * 1000).toStringAsFixed(1)} mW',
                AppColors.red400,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, color: AppColors.slate500, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: _powerBox(
                'AFTER',
                '${(currentPowerW * 1000).toStringAsFixed(1)} mW',
                improved ? AppColors.neonGreen : AppColors.amber,
              ),
            ),
          ],
        ),
        if (improved) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.trending_up, color: AppColors.neonGreen, size: 14),
              const SizedBox(width: 6),
              Text(
                'Power improved by ${((currentPowerW - prevPowerW) * 1000).abs().toStringAsFixed(1)} mW',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.neonGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Text(
          '$hh:$mm:$ss — ${switchEvent.title}',
          style: const TextStyle(fontSize: 10, color: AppColors.slate500),
        ),
      ],
    );
  }

  Widget _statusRow(IconData icon, Color color, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoBox(Color color, String title, String body) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.slate400),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _powerBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shade Detection Card
// ─────────────────────────────────────────────────────────────────────────────

class _ShadeDetectionCard extends StatelessWidget {
  final SystemModel system;
  const _ShadeDetectionCard({required this.system});

  @override
  Widget build(BuildContext context) {
    final shaded = system.panels
        .where(
          (p) =>
              p.operationalStatus == AppConstants.panelShaded ||
              p.voltage < AppConstants.shadedVoltageThreshold,
        )
        .toList();
    final bypassed = system.panels
        .where((p) => p.operationalStatus == AppConstants.panelBypassed)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (shaded.isEmpty && bypassed.isEmpty)
          const Text(
            'No shaded or bypassed panels detected.',
            style: TextStyle(fontSize: 12, color: AppColors.slate400),
          )
        else ...[
          for (final panel in shaded)
            _statusLine(
              '${panel.name} — ${panel.voltage.toStringAsFixed(2)} V',
              'SHADED',
              AppColors.amber,
            ),
          for (final panel in bypassed)
            _statusLine(panel.name, 'BYPASSED', AppColors.slate400),
        ],
        const SizedBox(height: 12),
        const Text(
          'PANEL HEALTH MAP',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.slate500,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: system.panels.map((panel) {
            final isLowV =
                panel.voltage < AppConstants.shadedVoltageThreshold;
            final isBypassed =
                panel.operationalStatus == AppConstants.panelBypassed;
            final color = isBypassed
                ? AppColors.slate500
                : isLowV
                ? AppColors.amber
                : AppColors.neonGreen;
            final tag = isBypassed ? 'BYPASS' : isLowV ? 'SHADED' : 'OK';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(
                '${panel.name} $tag',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _statusLine(String name, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$name  $status',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Switch History Card
// ─────────────────────────────────────────────────────────────────────────────

class _SwitchHistoryCard extends StatelessWidget {
  final List<SystemEvent> events;
  const _SwitchHistoryCard({required this.events});

  @override
  Widget build(BuildContext context) {
    final timeline = events.take(20).toList();
    if (timeline.isEmpty) {
      return const Text(
        'No switching events recorded yet.',
        style: TextStyle(fontSize: 12, color: AppColors.slate400),
      );
    }

    return Column(
      children: timeline.map((event) {
        final color = switch (event.severity) {
          EventSeverity.info => AppColors.cyan400,
          EventSeverity.warning => AppColors.amber,
          EventSeverity.fault || EventSeverity.critical => AppColors.red400,
        };
        final hh = event.timestamp.hour.toString().padLeft(2, '0');
        final mm = event.timestamp.minute.toString().padLeft(2, '0');
        final ss = event.timestamp.second.toString().padLeft(2, '0');
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(width: 1, height: 34, color: AppColors.dark600),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$hh:$mm:$ss',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slate500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    if (event.detail != null)
                      Text(
                        event.detail!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.slate400,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
