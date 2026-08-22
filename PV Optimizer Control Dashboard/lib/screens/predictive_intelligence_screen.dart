import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../widgets/status_badge.dart';

class PredictiveIntelligenceScreen extends StatelessWidget {
  const PredictiveIntelligenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                                Text('Predictive Intelligence', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                                StatusBadge(status: BadgeStatus.predictive),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text('AI-powered shading prediction and pre-emptive optimization', style: TextStyle(color: AppColors.slate600)),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.psychology_outlined, size: 20, color: AppColors.purple600),
                          SizedBox(width: 8),
                          Text('Model ${AppConstants.modelVersion}', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                        ],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Predictive Intelligence', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                          ),
                          const StatusBadge(status: BadgeStatus.predictive, small: true),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text('AI-powered prediction & optimization', style: TextStyle(fontSize: 13, color: AppColors.slate600)),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(Icons.psychology_outlined, size: 16, color: AppColors.purple600),
                          SizedBox(width: 6),
                          Text('Model ${AppConstants.modelVersion}', style: TextStyle(fontSize: 12, color: AppColors.slate600)),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

          // Active Predictions
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text('Active Predictions', style: TextStyle(fontSize: isWide ? 16 : 14, fontWeight: FontWeight.w600, color: AppColors.slate900)),
          ),
          ..._buildPredictions(isWide),
          const SizedBox(height: 16),

          // Power Prediction Chart
          _card(
            padding: isWide ? 24 : 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isWide ? '24-Hour Power Forecast' : 'Power Forecast', style: TextStyle(fontSize: isWide ? 16 : 14, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                SizedBox(height: isWide ? 4 : 2),
                Text(isWide ? 'Historical data (solid) vs AI predictions (dotted)' : 'Solid = actual, Dotted = predicted', style: TextStyle(fontSize: isWide ? 14 : 12, color: AppColors.slate600)),
                SizedBox(height: isWide ? 16 : 12),
                SizedBox(
                  height: isWide ? 300 : 200,
                  child: _buildPowerChart(),
                ),
                SizedBox(height: isWide ? 16 : 12),
                Container(
                  padding: EdgeInsets.all(isWide ? 16 : 12),
                  decoration: BoxDecoration(
                    color: AppColors.blue50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.blue200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.bolt, size: isWide ? 20 : 16, color: AppColors.blue600),
                      ),
                      SizedBox(width: isWide ? 12 : 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Predicted dip at 15:00', style: TextStyle(fontSize: isWide ? 14 : 12, fontWeight: FontWeight.w500, color: AppColors.blue900)),
                            SizedBox(height: isWide ? 4 : 2),
                            Text(isWide ? 'System will reconfigure 5 minutes before event to maintain optimal power output' : 'Auto-reconfigure 5 min before', style: TextStyle(fontSize: isWide ? 14 : 11, color: AppColors.blue700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Prediction Model Performance
          _responsiveGrid(
            cols: isWide ? 2 : 1,
            spacing: 16,
            children: [
              _card(
                padding: isWide ? 24 : 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isWide ? '7-Day Prediction Accuracy' : 'Accuracy', style: TextStyle(fontSize: isWide ? 16 : 14, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                    SizedBox(height: isWide ? 16 : 12),
                    SizedBox(
                      height: isWide ? 200 : 150,
                      child: _buildAccuracyChart(),
                    ),
                    SizedBox(height: isWide ? 16 : 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Average', style: TextStyle(fontSize: isWide ? 14 : 12, color: AppColors.slate600)),
                        Text('87.9%', style: TextStyle(fontSize: isWide ? 24 : 20, fontWeight: FontWeight.bold, color: AppColors.slate900)),
                      ],
                    ),
                  ],
                ),
              ),
              _card(
                padding: isWide ? 24 : 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Intelligence Features', style: TextStyle(fontSize: isWide ? 16 : 14, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                    SizedBox(height: isWide ? 16 : 12),
                    ...[
                      _FeatureItem(Icons.psychology_outlined, isWide ? 'ML-based shading prediction' : 'ML shading prediction'),
                      _FeatureItem(Icons.trending_up, 'Weather integration'),
                      _FeatureItem(Icons.access_time, 'Pattern analysis'),
                      _FeatureItem(Icons.bolt, 'Real-time adaptation'),
                    ].map((f) => Padding(
                          padding: EdgeInsets.only(bottom: isWide ? 12 : 8),
                          child: Container(
                            padding: EdgeInsets.all(isWide ? 12 : 10),
                            decoration: BoxDecoration(
                              color: AppColors.slate50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: isWide ? 32 : 28,
                                  height: isWide ? 32 : 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.purple100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(f.icon, size: isWide ? 16 : 14, color: AppColors.purple600),
                                ),
                                SizedBox(width: isWide ? 12 : 8),
                                Expanded(child: Text(f.label, style: TextStyle(fontSize: isWide ? 14 : 12, color: AppColors.slate700))),
                                const StatusBadge(status: BadgeStatus.active, small: true),
                              ],
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Model Stats
          _responsiveGrid(
            cols: isWide ? 4 : 2,
            spacing: isWide ? 16 : 8,
            children: [
              _statCard('Predictions', '8', '7 accurate', AppColors.green600, isWide),
              _statCard('Power Saved', '12.4 kW', 'via pre-emption', AppColors.slate600, isWide),
              _statCard('Confidence', '85%', 'avg. this week', AppColors.slate600, isWide),
              _statCard('Lead Time', '45 min', 'avg. prediction', AppColors.slate600, isWide),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  List<Widget> _buildPredictions(bool isWide) {
    final predictions = [
      _Prediction('PRED-001', ['S-784', 'S-785', 'S-786'], '14:15 - 15:30', 87, 3.2, true, '42 min'),
      _Prediction('PRED-002', ['S-793'], '16:45 - 17:15', 72, 1.1, true, '3 hr 12 min'),
    ];

    return predictions.map((p) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Container(
          padding: EdgeInsets.all(isWide ? 24 : 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.yellow50, AppColors.orange50]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.yellow200),
          ),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.yellow500,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.warning_amber_rounded, size: 24, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: _predictionContent(p, isWide)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.yellow500,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.warning_amber_rounded, size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('Shading Event', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                                  const SizedBox(width: 8),
                                  const StatusBadge(status: BadgeStatus.warning, small: true),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(p.id, style: const TextStyle(fontSize: 11, color: AppColors.slate600)),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.access_time, size: 14, color: AppColors.slate600),
                            const SizedBox(width: 4),
                            Text(p.timeUntil, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.slate600)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _responsiveGrid(
                      cols: 2,
                      spacing: 8,
                      children: [
                        _infoBoxMobile('Panels', p.panels.join(', ')),
                        _infoBoxMobile('Window', p.timeWindow),
                        _infoBoxMobile('Confidence', '${p.confidence}%'),
                        _infoBoxMobile('Est. Loss', '${p.expectedLoss} kW'),
                      ],
                    ),
                    if (p.mitigationScheduled) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.green500, shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text('Reconfiguration scheduled', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.green700)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        ),
      );
    }).toList();
  }

  Widget _predictionContent(_Prediction p, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('Partial Shading Event', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                const StatusBadge(status: BadgeStatus.warning, small: true),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, size: 16, color: AppColors.slate600),
                const SizedBox(width: 8),
                Text(p.timeUntil, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.slate600)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text('Prediction ID: ${p.id}', style: const TextStyle(fontSize: 14, color: AppColors.slate600)),
        const SizedBox(height: 12),
        _responsiveGrid(
          cols: isWide ? 4 : 2,
          spacing: 16,
          children: [
            _infoBox('Affected Panels', null, panelChips: p.panels),
            _infoBox('Time Window', p.timeWindow),
            _confidenceBox(p.confidence),
            _infoBox('Expected Loss', '${p.expectedLoss} kW'),
          ],
        ),
        if (p.mitigationScheduled) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.green500, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  const Text('Pre-emptive reconfiguration scheduled', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.green700)),
                ],
              ),
              const Text('• Topology will adapt to minimize impact', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _infoBoxMobile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.slate600)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate900)),
        ],
      ),
    );
  }

  Widget _infoBox(String label, String? value, {List<String>? panelChips}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.slate600)),
          const SizedBox(height: 4),
          if (panelChips != null)
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: panelChips
                  .map((p) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.slate100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(p, style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppColors.slate700)),
                      ))
                  .toList(),
            )
          else
            Text(value!, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
        ],
      ),
    );
  }

  Widget _confidenceBox(int confidence) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Confidence', style: TextStyle(fontSize: 12, color: AppColors.slate600)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.slate200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: confidence / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.yellow500,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('$confidence%', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPowerChart() {
    final actualSpots = [
      const FlSpot(0, 8.2),
      const FlSpot(1, 24.5),
      const FlSpot(2, 42.8),
      const FlSpot(3, 52.1),
      const FlSpot(4, 48.3),
      const FlSpot(5, 47.8),
    ];
    final predictedSpots = [
      const FlSpot(5, 47.8),
      const FlSpot(6, 38.2),
      const FlSpot(7, 42.5),
      const FlSpot(8, 35.8),
      const FlSpot(9, 22.4),
      const FlSpot(10, 8.6),
    ];
    final labels = ['06:00', '08:00', '10:00', '12:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00', '19:00'];

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 60,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (_) => FlLine(color: AppColors.slate200, strokeWidth: 1),
          getDrawingVerticalLine: (_) => FlLine(color: AppColors.slate200, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40, interval: 10,
              getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx >= 0 && idx < labels.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(labels[idx], style: const TextStyle(fontSize: 10, color: AppColors.slate500)),
                  );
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
            spots: actualSpots,
            isCurved: true,
            color: AppColors.green500,
            barWidth: 2,
            belowBarData: BarAreaData(show: true, color: AppColors.green500.withValues(alpha: 0.2)),
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: predictedSpots,
            isCurved: true,
            color: AppColors.blue500,
            barWidth: 2,
            dashArray: [5, 5],
            belowBarData: BarAreaData(show: true, color: AppColors.blue500.withValues(alpha: 0.1)),
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  Widget _buildAccuracyChart() {
    final data = [84.0, 88.0, 91.0, 86.0, 89.0, 87.0, 90.0];
    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) => FlLine(color: AppColors.slate200, strokeWidth: 1),
          getDrawingVerticalLine: (_) => FlLine(color: AppColors.slate200, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 32, interval: 20,
              getTitlesWidget: (v, _) => Text('${v.toInt()}', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx >= 0 && idx < labels.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(labels[idx], style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                  );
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
            color: AppColors.purple600,
            barWidth: 2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(radius: 4, color: AppColors.purple600, strokeColor: Colors.white, strokeWidth: 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, String sub, Color subColor, bool isWide) {
    return _card(
      padding: isWide ? 24 : 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: isWide ? 14 : 12, color: AppColors.slate600)),
          SizedBox(height: isWide ? 4 : 2),
          Text(value, style: TextStyle(fontSize: isWide ? 30 : 22, fontWeight: FontWeight.bold, color: AppColors.slate900)),
          Text(sub, style: TextStyle(fontSize: isWide ? 14 : 11, fontWeight: FontWeight.w500, color: subColor)),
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

  static Widget _responsiveGrid({required int cols, required double spacing, required List<Widget> children}) {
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

class _Prediction {
  final String id;
  final List<String> panels;
  final String timeWindow;
  final int confidence;
  final double expectedLoss;
  final bool mitigationScheduled;
  final String timeUntil;
  _Prediction(this.id, this.panels, this.timeWindow, this.confidence, this.expectedLoss, this.mitigationScheduled, this.timeUntil);
}

class _FeatureItem {
  final IconData icon;
  final String label;
  _FeatureItem(this.icon, this.label);
}
