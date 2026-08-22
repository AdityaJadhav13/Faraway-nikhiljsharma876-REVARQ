import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../models/insight_model.dart';
import '../providers/system_provider.dart';
import '../services/ai_service.dart';

/// AI Insights screen — driven entirely by live [SystemModel] telemetry.
///
/// Layout
/// ──────
/// 1. Header bar — model version, last-refresh timestamp
/// 2. Generate AI Summary button — calls local (or OpenAI) summary
/// 3. Live insight list — InsightCards sorted by severity
/// 4. "All clear" empty state when no insights are raised
///
/// All data originates in [SystemProvider] → [AiService.generateInsights].
/// No values are hardcoded or mocked.
class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  // Lazily constructed — shared between rebuilds.
  final AiService _ai = AiService();

  String? _summary;
  bool _summaryLoading = false;

  /// Track last recorded timestamp to avoid duplicate samples on re-renders.
  DateTime? _lastRecorded;

  Future<void> _generateSummary(BuildContext ctx) async {
    if (_summaryLoading) return;
    final system = ctx.read<SystemProvider>().system;
    final insights = _ai.generateInsights(system);
    setState(() {
      _summaryLoading = true;
      _summary = null;
    });
    try {
      final text = await _ai.generateNaturalLanguageSummary(
        system,
        insights: insights,
        // openAiApiKey: 'sk-…',  // uncomment and inject key when ready
      );
      if (mounted) setState(() => _summary = text);
    } finally {
      if (mounted) setState(() => _summaryLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SystemProvider>();
    final system = provider.system;
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;

    // Feed latest power reading once per telemetry tick (not once per render).
    if (_lastRecorded == null || system.lastUpdated.isAfter(_lastRecorded!)) {
      _ai.recordSample(system.totalPvPower);
      _lastRecorded = system.lastUpdated;
    }
    final insights = _ai.generateInsights(system);

    final criticals = insights
        .where((i) => i.severity == InsightSeverity.critical)
        .length;
    final warnings = insights
        .where((i) => i.severity == InsightSeverity.warning)
        .length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ───────────────────────────────────────────────────────
          _Header(
            insightCount: insights.length,
            criticalCount: criticals,
            warningCount: warnings,
            lastUpdated: system.lastUpdated,
          ),
          const SizedBox(height: 12),

          // ── Summary button + result ───────────────────────────────────────
          _SummaryPanel(
            summary: _summary,
            loading: _summaryLoading,
            onGenerate: () => _generateSummary(context),
          ),
          const SizedBox(height: 16),

          // ── Insight list ──────────────────────────────────────────────────
          if (insights.isEmpty)
            _AllClearBanner()
          else
            ...insights.map(
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InsightCard(insight: i, wide: isWide),
              ),
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final int insightCount, criticalCount, warningCount;
  final DateTime lastUpdated;

  const _Header({
    required this.insightCount,
    required this.criticalCount,
    required this.warningCount,
    required this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.purple600.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.psychology_outlined,
              size: 24,
              color: AppColors.purple600,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Insights Engine',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate200,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Model ${AppConstants.modelVersion}  ·  '
                  'Updated ${_ago(lastUpdated)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),
          ),
          // Severity badges
          if (criticalCount > 0) _Badge(criticalCount, AppColors.red500),
          if (warningCount > 0) ...[
            const SizedBox(width: 6),
            _Badge(warningCount, AppColors.amber),
          ],
          if (insightCount == 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.neonGreen.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'ALL CLEAR',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.neonGreen,
                  letterSpacing: 0.8,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inSeconds < 5) return 'just now';
    if (d.inSeconds < 60) return '${d.inSeconds}s ago';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    return '${d.inHours}h ago';
  }
}

class _Badge extends StatelessWidget {
  final int count;
  final Color color;
  const _Badge(this.count, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      '$count',
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Summary panel
// ─────────────────────────────────────────────────────────────────────────────

class _SummaryPanel extends StatelessWidget {
  final String? summary;
  final bool loading;
  final VoidCallback onGenerate;

  const _SummaryPanel({
    required this.summary,
    required this.loading,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'AI Summary',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate500,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: loading ? null : onGenerate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: loading
                        ? AppColors.dark600
                        : AppColors.purple600.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: loading
                          ? AppColors.dark500
                          : AppColors.purple600.withValues(alpha: 0.4),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            color: AppColors.purple600,
                          ),
                        )
                      : const Text(
                          'Generate',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.purple600,
                          ),
                        ),
                ),
              ),
            ],
          ),
          if (summary != null) ...[
            const SizedBox(height: 10),
            Text(
              summary!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.slate300,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// InsightCard
// ─────────────────────────────────────────────────────────────────────────────

class InsightCard extends StatefulWidget {
  final InsightModel insight;
  final bool wide;
  const InsightCard({super.key, required this.insight, this.wide = false});

  @override
  State<InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<InsightCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ins = widget.insight;
    final color = _severityColor(ins.severity);
    final icon = _severityIcon(ins.severity);
    final catLabel = _categoryLabel(ins.category);
    final diff = DateTime.now().difference(ins.timestamp);
    final ts = diff.inSeconds < 60
        ? '${diff.inSeconds}s ago'
        : diff.inMinutes < 60
        ? '${diff.inMinutes}m ago'
        : '${diff.inHours}h ago';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _expanded ? color.withValues(alpha: 0.5) : AppColors.dark600,
        ),
      ),
      child: Column(
        children: [
          // ── Row ─────────────────────────────────────────────────────────
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Severity icon
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 17, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ins.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: ins.requiresAction
                                      ? color
                                      : AppColors.slate200,
                                ),
                              ),
                            ),
                            if (ins.requiresAction)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'ACTION',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            _Pill(
                              catLabel,
                              color.withValues(alpha: 0.15),
                              color,
                            ),
                            const SizedBox(width: 6),
                            _Pill(
                              _severityLabel(ins.severity),
                              color.withValues(alpha: 0.10),
                              color,
                            ),
                            const Spacer(),
                            Text(
                              ts,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.slate600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: AppColors.slate600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Expanded detail ──────────────────────────────────────────────
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: AppColors.dark600, thickness: 1, height: 12),
                  Text(
                    ins.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slate400,
                      height: 1.55,
                    ),
                  ),
                  if (ins.metricLabel != null && ins.metricValue != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: color.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${ins.metricLabel}: ',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.slate500,
                                ),
                              ),
                              Text(
                                ins.metricValue!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Color _severityColor(InsightSeverity s) => switch (s) {
    InsightSeverity.critical => AppColors.red400,
    InsightSeverity.warning => AppColors.amber,
    InsightSeverity.info => AppColors.cyan400,
  };

  static IconData _severityIcon(InsightSeverity s) => switch (s) {
    InsightSeverity.critical => Icons.emergency,
    InsightSeverity.warning => Icons.warning_amber_outlined,
    InsightSeverity.info => Icons.info_outline,
  };

  static String _severityLabel(InsightSeverity s) => switch (s) {
    InsightSeverity.critical => 'CRITICAL',
    InsightSeverity.warning => 'WARNING',
    InsightSeverity.info => 'INFO',
  };

  static String _categoryLabel(InsightCategory c) => switch (c) {
    InsightCategory.performance => 'PERFORMANCE',
    InsightCategory.fault => 'FAULT',
    InsightCategory.optimization => 'OPTIMIZATION',
    InsightCategory.forecast => 'FORECAST',
  };
}

class _Pill extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const _Pill(this.text, this.bg, this.fg);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w700,
        color: fg,
        letterSpacing: 0.5,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// All-clear empty state
// ─────────────────────────────────────────────────────────────────────────────

class _AllClearBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 36),
    decoration: BoxDecoration(
      color: AppColors.dark800,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.dark600),
    ),
    child: const Column(
      children: [
        Icon(Icons.check_circle_outline, size: 36, color: AppColors.neonGreen),
        SizedBox(height: 12),
        Text(
          'All Systems Nominal',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.slate300,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'No anomalies or recommendations at this time.',
          style: TextStyle(fontSize: 12, color: AppColors.slate500),
        ),
      ],
    ),
  );
}
