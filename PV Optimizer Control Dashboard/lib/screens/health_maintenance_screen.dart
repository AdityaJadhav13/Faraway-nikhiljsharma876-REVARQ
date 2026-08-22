import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';
import '../widgets/status_badge.dart';

class _PanelHealth {
  final String id;
  final int health;
  final String status;
  final double degradationRate;
  final String lastMaintenance;
  final String nextMaintenance;
  final List<String> issues;
  _PanelHealth(this.id, this.health, this.status, this.degradationRate, this.lastMaintenance, this.nextMaintenance, this.issues);
}

class HealthMaintenanceScreen extends StatelessWidget {
  const HealthMaintenanceScreen({super.key});

  /// Derive issues from live panel data.
  static List<String> _issuesFor(dynamic p) {
    final issues = <String>[];
    final status = p.healthStatus as String;
    final temp = p.temperature as double;
    final eff = p.efficiency as double;
    if (temp > 45) issues.add('High temperature (${temp.toStringAsFixed(1)} °C)');
    if (status == AppConstants.statusFault) issues.add('Fault condition detected');
    if (status == AppConstants.statusDegraded) issues.add('Severe efficiency degradation');
    if (status == AppConstants.statusWarning && eff < 80) issues.add('Gradual efficiency decline');
    if (!(p.isOn as bool)) issues.add('Panel offline / relay open');
    return issues;
  }

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final livePanels = context.watch<SystemProvider>().system.panels;

    // Map live PanelModel → _PanelHealth for display
    final panels = livePanels.map((p) {
      final health = p.efficiency.clamp(0.0, 100.0).round();
      final degradationRate = ((100.0 - p.efficiency) / 20.0)
          .clamp(0.1, 5.0);
      return _PanelHealth(
        p.name,
        health,
        p.healthStatus,
        double.parse(degradationRate.toStringAsFixed(1)),
        'on record',
        health < 60 ? 'ASAP' : health < 85 ? 'Soon' : 'On schedule',
        _issuesFor(p),
      );
    }).toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header
          _card(
            padding: isWide ? 24 : 16,
            child: isWide
                ? Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: const [
                                Text('Health & Maintenance', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                                StatusBadge(status: BadgeStatus.active),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text('Panel-level health monitoring and O&M intelligence', style: TextStyle(color: AppColors.slate600)),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.monitor_heart_outlined, size: 20, color: AppColors.green600),
                          SizedBox(width: 8),
                          Text('Real-time diagnostics', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                        ],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Expanded(child: Text('Health & Maintenance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.slate900))),
                          StatusBadge(status: BadgeStatus.active, small: true),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(Icons.monitor_heart_outlined, size: 16, color: AppColors.green600),
                          SizedBox(width: 6),
                          Text('Real-time diagnostics', style: TextStyle(fontSize: 12, color: AppColors.slate600)),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

          // Summary Cards — computed from live data
          Builder(builder: (context) {
            final avgHealth = panels.isEmpty
                ? 0
                : (panels.fold<int>(0, (s, p) => s + p.health) /
                      panels.length)
                      .round();
            final alertCount =
                panels.where((p) => p.issues.isNotEmpty).length;
            final avgDeg = panels.isEmpty
                ? 0.0
                : panels.fold<double>(
                      0.0,
                      (s, p) => s + p.degradationRate,
                    ) /
                    panels.length;
            final urgentCount =
                panels.where((p) => p.nextMaintenance == 'ASAP').length;
            return _grid(
              cols: isWide ? 4 : 2,
              spacing: isWide ? 16 : 8,
              children: [
                _summaryCard(Icons.check_circle_outline, AppColors.green600, isWide ? 'Avg Health Score' : 'Health', '$avgHealth%', '${panels.length} panels', null, null, isWide),
                _summaryCard(Icons.error_outline, AppColors.yellow600, 'Alerts', '$alertCount', null, alertCount == 0 ? 'All nominal' : '$alertCount panel${alertCount > 1 ? 's' : ''} need attention', alertCount > 0 ? AppColors.yellow600 : null, isWide),
                _summaryCard(Icons.trending_down, AppColors.slate600, isWide ? 'Avg Degradation' : 'Degrade', '${avgDeg.toStringAsFixed(1)}%', 'per year', null, null, isWide),
                _summaryCard(Icons.build_outlined, AppColors.blue600, isWide ? 'Maintenance Due' : 'Service', '$urgentCount', null, urgentCount == 0 ? 'All on schedule' : '$urgentCount urgent', urgentCount > 0 ? AppColors.red600 : null, isWide),
              ],
            );
          }),
          const SizedBox(height: 16),

          // Critical Alert — shown only when at least one panel is critical
          Builder(builder: (context) {
            final critical = panels
                .where((p) =>
                    p.status == AppConstants.statusFault ||
                    p.status == AppConstants.statusDegraded ||
                    p.health < 60)
                .toList();
            if (critical.isEmpty) return const SizedBox.shrink();
            final worst = critical.reduce(
              (a, b) => a.health < b.health ? a : b,
            );
            return Container(
              width: double.infinity,
              padding: EdgeInsets.all(isWide ? 20 : 14),
              decoration: BoxDecoration(
                color: AppColors.red400.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.red400.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: isWide ? 44 : 36,
                    height: isWide ? 44 : 36,
                    decoration: BoxDecoration(
                      color: AppColors.red500,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.error_outline,
                      size: isWide ? 22 : 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Critical Maintenance Required',
                                style: TextStyle(
                                  fontSize: isWide ? 15 : 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.red300,
                                ),
                              ),
                            ),
                            const StatusBadge(
                              status: BadgeStatus.fault,
                              small: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${worst.id} has ${worst.health}% health — ${worst.issues.isNotEmpty ? worst.issues.first : "immediate inspection required"}.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.slate400,
                          ),
                        ),
                        if (critical.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${critical.length - 1} more panel${critical.length > 2 ? 's' : ''} also need attention.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.slate500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),

          // Panel Health List
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Panel Health Overview', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                const SizedBox(height: 16),
                ...panels.map((p) => _buildPanelHealthRow(p, isWide)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Charts
          _grid(
            cols: isWide ? 2 : 1,
            spacing: 16,
            children: [
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('6-Month Health Trend', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                    const SizedBox(height: 16),
                    SizedBox(height: 250, child: _buildHealthTrendChart()),
                    const SizedBox(height: 12),
                    const Text('Normal degradation pattern. System compensating via topology optimization.', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                  ],
                ),
              ),
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Degradation Rate by Panel', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                    const SizedBox(height: 16),
                    SizedBox(height: 250, child: _buildDegradationChart(panels)),
                    const SizedBox(height: 12),
                    const Text('Panel S-788 showing accelerated degradation. Immediate attention required.', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Maintenance Recommendations
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Maintenance Recommendations', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                const SizedBox(height: 16),
                ...[
                  _Rec('critical', 'S-788', 'Replace panel or bypass permanently', 'Severe degradation affecting array performance', 'High - currently reducing overall output by ~8%'),
                  _Rec('medium', 'S-786', 'Inspect for soiling or physical damage', 'Gradual efficiency decline detected', 'Medium - topology compensating effectively'),
                  _Rec('low', 'S-793', 'Monitor closely, schedule routine cleaning', 'Minor performance variance', 'Low - within normal parameters'),
                ].map((rec) {
                  Color bgColor, borderColor;
                  BadgeStatus badgeStatus;
                  String badgeLabel;
                  if (rec.priority == 'critical') {
                    bgColor = AppColors.red50;
                    borderColor = AppColors.red200;
                    badgeStatus = BadgeStatus.fault;
                    badgeLabel = 'CRITICAL';
                  } else if (rec.priority == 'medium') {
                    bgColor = AppColors.yellow50;
                    borderColor = AppColors.yellow200;
                    badgeStatus = BadgeStatus.warning;
                    badgeLabel = 'MEDIUM';
                  } else {
                    bgColor = AppColors.blue50;
                    borderColor = AppColors.blue200;
                    badgeStatus = BadgeStatus.info;
                    badgeLabel = 'LOW';
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(rec.panel, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600, color: AppColors.slate900)),
                              StatusBadge(status: badgeStatus, label: badgeLabel, small: true),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(rec.action, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.slate900)),
                          const SizedBox(height: 4),
                          Text('Reason: ${rec.reason}', style: const TextStyle(fontSize: 14, color: AppColors.slate700)),
                          Text('Impact: ${rec.impact}', style: const TextStyle(fontSize: 14, color: AppColors.slate600)),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPanelHealthRow(_PanelHealth panel, bool isWide) {
    Color bgColor, borderColor;
    if (panel.health >= 90) {
      bgColor = AppColors.green50;
      borderColor = AppColors.green200;
    } else if (panel.health >= 70) {
      bgColor = AppColors.yellow50;
      borderColor = AppColors.yellow200;
    } else {
      bgColor = AppColors.red50;
      borderColor = AppColors.red200;
    }

    Color healthColor;
    if (panel.health >= 90) {
      healthColor = AppColors.green600;
    } else if (panel.health >= 70) {
      healthColor = AppColors.yellow600;
    } else {
      healthColor = AppColors.red600;
    }

    final badgeStatus = panel.status == 'healthy'
        ? BadgeStatus.healthy
        : panel.status == 'warning'
            ? BadgeStatus.warning
            : BadgeStatus.degraded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(panel.id, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600, color: AppColors.slate900)),
                      StatusBadge(status: badgeStatus, small: true),
                      if (panel.issues.isNotEmpty)
                        Text('${panel.issues.length} issue${panel.issues.length > 1 ? 's' : ''}', style: const TextStyle(fontSize: 12, color: AppColors.slate600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _infoRow('Health Score:', '${panel.health}%', healthColor),
                      _infoRow('Degradation:', '${panel.degradationRate}%/yr', AppColors.slate900),
                      _infoRow('Last Service:', _formatDate(panel.lastMaintenance), AppColors.slate900),
                      _infoRow(
                        'Next Service:',
                        panel.nextMaintenance == 'ASAP' ? 'ASAP' : _formatDate(panel.nextMaintenance),
                        panel.nextMaintenance == 'ASAP' ? AppColors.red600 : AppColors.slate900,
                      ),
                    ],
                  ),
                  if (panel.issues.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: panel.issues
                          .map((issue) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.slate200),
                                ),
                                child: Text(issue, style: const TextStyle(fontSize: 12, color: AppColors.slate700)),
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            _buildCircularProgress(panel.health, healthColor),
          ],
        ),
      ),
    );
  }

  Widget _buildCircularProgress(int health, Color color) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(
              value: health / 100,
              backgroundColor: AppColors.slate200,
              color: color,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
            ),
          ),
          Center(
            child: Text(
              '$health',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.slate600)),
        const SizedBox(width: 8),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }

  String _formatDate(String dateStr) {
    try {
      final d = DateTime.parse(dateStr);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[d.month - 1]} ${d.day}';
    } catch (_) {
      return dateStr;
    }
  }

  Widget _buildHealthTrendChart() {
    final data = [92.0, 91.0, 90.0, 89.0, 88.0, 87.0, 87.0];
    final labels = ['Aug', 'Sep', 'Oct', 'Nov', 'Dec', 'Jan', 'Feb'];

    return LineChart(
      LineChartData(
        minY: 80,
        maxY: 100,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) => FlLine(color: AppColors.slate200, strokeWidth: 1),
          getDrawingVerticalLine: (_) => FlLine(color: AppColors.slate200, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32, interval: 5,
              getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true, interval: 1,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx >= 0 && idx < labels.length) {
                  return Padding(padding: const EdgeInsets.only(top: 8), child: Text(labels[idx], style: const TextStyle(fontSize: 12, color: AppColors.slate500)));
                }
                return const SizedBox();
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(data.length, (i) => FlSpot(i.toDouble(), data[i])),
            isCurved: true,
            color: AppColors.green500,
            barWidth: 2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(radius: 4, color: AppColors.green500, strokeColor: Colors.white, strokeWidth: 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDegradationChart(List<_PanelHealth> panels) {
    return BarChart(
      BarChartData(
        maxY: 4,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) => FlLine(color: AppColors.slate200, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32, interval: 1,
              getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx >= 0 && idx < panels.length) {
                  return Padding(padding: const EdgeInsets.only(top: 8), child: Text(panels[idx].id, style: const TextStyle(fontSize: 10, color: AppColors.slate500)));
                }
                return const SizedBox();
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(panels.length, (i) => BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: panels[i].degradationRate,
              color: AppColors.blue500,
              width: 20,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
            ),
          ],
        )),
      ),
    );
  }

  Widget _summaryCard(IconData icon, Color iconColor, String label, String value, String? sub, [String? subAlt, Color? subAltColor, bool isWide = true]) {
    return _card(
      padding: isWide ? 24 : 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: isWide ? 20 : 16, color: iconColor),
              SizedBox(width: isWide ? 12 : 8),
              Expanded(child: Text(label, style: TextStyle(fontSize: isWide ? 14 : 11, color: AppColors.slate600), overflow: TextOverflow.ellipsis)),
            ],
          ),
          SizedBox(height: isWide ? 8 : 4),
          Text(value, style: TextStyle(fontSize: isWide ? 30 : 20, fontWeight: FontWeight.bold, color: AppColors.slate900)),
          if (sub != null) Text(sub, style: TextStyle(fontSize: isWide ? 14 : 11, color: AppColors.slate600)),
          if (subAlt != null) Text(subAlt, style: TextStyle(fontSize: isWide ? 14 : 11, color: subAltColor ?? AppColors.slate600)),
        ],
      ),
    );
  }


  static Widget _card({required Widget child, double padding = 24}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: child,
    );
  }

  static Widget _grid({required int cols, required double spacing, required List<Widget> children}) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < cols && i + j < children.length; j++) {
        if (j > 0) rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(Expanded(child: children[i + j]));
      }
      final remaining = cols - (children.length - i).clamp(0, cols);
      for (var j = 0; j < remaining; j++) {
        rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(const Expanded(child: SizedBox()));
      }
      if (i > 0) rows.add(SizedBox(height: spacing));
      rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: rowChildren));
    }
    return Column(children: rows);
  }
}

class _Rec {
  final String priority, panel, action, reason, impact;
  _Rec(this.priority, this.panel, this.action, this.reason, this.impact);
}
