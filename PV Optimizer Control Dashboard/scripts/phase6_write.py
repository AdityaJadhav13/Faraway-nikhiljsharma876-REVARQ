#!/usr/bin/env python3
"""Phase 6 — AI Integration: insight_model.dart, ai_service.dart, ai_screen.dart."""
import os

BASE = '/Users/adityajadhav/Downloads/solar_intelligence_flutter'

FILES = {}

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/models/insight_model.dart'] = r"""
/// Severity tiers for AI-generated insights.
enum InsightSeverity { info, warning, critical }

/// Functional category of an insight — drives icon and filter logic.
enum InsightCategory { performance, fault, optimization, forecast }

/// Immutable, explainable AI insight record.
///
/// All values are deterministic and sourced from [SystemModel].
/// The AI layer never fabricates data — every field is traceable to a sensor.
class InsightModel {
  final String id;
  final String title;
  final String description;
  final InsightSeverity severity;
  final InsightCategory category;
  final DateTime timestamp;

  /// True when the operator should take action now.
  final bool requiresAction;

  /// Optional numeric evidence value (e.g. "42 °C", "74%").
  final String? metricLabel;
  final String? metricValue;

  const InsightModel({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.category,
    required this.timestamp,
    this.requiresAction = false,
    this.metricLabel,
    this.metricValue,
  });

  factory InsightModel.fromJson(Map<String, dynamic> j) => InsightModel(
        id: j['id'] as String? ?? '',
        title: j['title'] as String? ?? '',
        description: j['description'] as String? ?? '',
        severity: InsightSeverity.values.firstWhere(
          (s) => s.name == (j['severity'] as String? ?? 'info'),
          orElse: () => InsightSeverity.info,
        ),
        category: InsightCategory.values.firstWhere(
          (c) => c.name == (j['category'] as String? ?? 'performance'),
          orElse: () => InsightCategory.performance,
        ),
        timestamp: j['timestamp'] != null
            ? DateTime.tryParse(j['timestamp'] as String) ?? DateTime.now()
            : DateTime.now(),
        requiresAction: j['requiresAction'] as bool? ?? false,
        metricLabel: j['metricLabel'] as String?,
        metricValue: j['metricValue'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'severity': severity.name,
        'category': category.name,
        'timestamp': timestamp.toIso8601String(),
        'requiresAction': requiresAction,
        if (metricLabel != null) 'metricLabel': metricLabel,
        if (metricValue != null) 'metricValue': metricValue,
      };

  InsightModel copyWith({
    String? id,
    String? title,
    String? description,
    InsightSeverity? severity,
    InsightCategory? category,
    DateTime? timestamp,
    bool? requiresAction,
    String? metricLabel,
    String? metricValue,
  }) =>
      InsightModel(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        severity: severity ?? this.severity,
        category: category ?? this.category,
        timestamp: timestamp ?? this.timestamp,
        requiresAction: requiresAction ?? this.requiresAction,
        metricLabel: metricLabel ?? this.metricLabel,
        metricValue: metricValue ?? this.metricValue,
      );

  @override
  String toString() => 'InsightModel($id · ${severity.name} · $title)';
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/services/ai_service.dart'] = r"""
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/insight_model.dart';
import '../models/panel_model.dart';
import '../models/system_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// AiService
// ─────────────────────────────────────────────────────────────────────────────

/// Deterministic, rule-based AI insight engine for the Solar Intelligence Platform.
///
/// Design principles
/// ─────────────────
/// 1. PRIMARY LAYER: rule-based logic using real [SystemModel] telemetry — always runs.
/// 2. SECONDARY LAYER: [generateNaturalLanguageSummary] calls OpenAI when available
///    and falls back to a local summary on any failure.
/// 3. The AI NEVER triggers hardware commands — it only surfaces insights.
///    The UI presents them; the operator decides; the Provider executes.
/// 4. Every insight is traceable to a specific sensor value.
/// 5. Runs synchronously (O(n panels)) — safe on the UI thread for ≤ 64 panels.
///    For larger arrays wrap [generateInsights] in Flutter's `compute()`.
///
/// Nominal panel rated power: [PanelModel.ratedPowerW] = 400 W.
/// Thresholds and limits are defined as private constants at the top of the class.
class AiService {
  // ── Thresholds ─────────────────────────────────────────────────────────────

  /// Panel is underperforming if its output is below this fraction of average.
  static const double _underperformRatio = 0.80;

  /// Temperature above which a panel is considered critically overheated (°C).
  static const double _overheatThresholdC = 65.0;

  /// Temperature range that warrants a warning before overheating (°C).
  static const double _tempWarnThresholdC = 55.0;

  /// System efficiency below this percentage triggers an optimisation insight.
  static const double _efficiencyThreshold = 85.0;

  /// Battery SOC at which AUTO mode is beneficial (%).
  static const double _highSocThreshold = 95.0;

  /// Battery SOC below which low-battery insight is raised (%).
  static const double _lowSocThreshold = 20.0;

  /// Minimum absolute power (W) for a panel to be considered "active enough"
  /// to participate in the average used for underperformance detection.
  static const double _activeThresholdW = 5.0;

  /// Expected minimum irradiance-based PV power fraction (of total rated).
  /// Below this, a low-production insight is generated.
  static const double _lowProductionFraction = 0.15;

  /// Number of historic power readings kept for forecast calculation.
  static const int maxHistoryDepth = 30;

  // ── State (history for forecast) ──────────────────────────────────────────

  final List<_PowerSample> _history = [];

  /// Feed a new power reading.  Called by [SystemProvider] after each successful fetch.
  void recordSample(double totalPvPowerW) {
    _history.add(_PowerSample(DateTime.now(), totalPvPowerW));
    if (_history.length > maxHistoryDepth) _history.removeAt(0);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PRIMARY — generateInsights()
  // ─────────────────────────────────────────────────────────────────────────

  /// Run all detection rules against [system] and return a sorted insight list.
  ///
  /// Sort order: CRITICAL → WARNING → INFO, then newest first within tier.
  /// All insights have deterministic IDs so the UI can deduplicate across polls.
  List<InsightModel> generateInsights(SystemModel system) {
    final results = <InsightModel>[];

    _detectPanelIssues(system, results);
    _detectSystemEfficiency(system, results);
    _detectModeSuggestion(system, results);
    _detectLowProduction(system, results);
    _detectBatteryState(system, results);
    _detectFaultCondition(system, results);

    final forecast = _buildForecastInsight();
    if (forecast != null) results.add(forecast);

    // Sort: critical → warning → info, newest first within same severity.
    results.sort((a, b) {
      final sevCmp = b.severity.index.compareTo(a.severity.index);
      if (sevCmp != 0) return sevCmp;
      return b.timestamp.compareTo(a.timestamp);
    });

    return results;
  }

  // ── Rule 1: Per-Panel performance & temperature ───────────────────────────

  void _detectPanelIssues(SystemModel system, List<InsightModel> out) {
    final activePanels =
        system.panels.where((p) => p.isOn && p.power >= _activeThresholdW).toList();
    if (activePanels.isEmpty) return;

    final avgPower =
        activePanels.fold(0.0, (s, p) => s + p.power) / activePanels.length;

    for (final panel in system.panels) {
      // Overtemperature (critical)
      if (panel.temperature >= _overheatThresholdC) {
        out.add(InsightModel(
          id: 'overheat_${panel.id}',
          title: '${panel.name} Overheating',
          description:
              '${panel.name} temperature is ${panel.temperature.toStringAsFixed(1)} °C — '
              'exceeds safe limit (${_overheatThresholdC.toInt()} °C). '
              'Automatic shutdown is recommended.',
          severity: InsightSeverity.critical,
          category: InsightCategory.fault,
          timestamp: DateTime.now(),
          requiresAction: true,
          metricLabel: 'Temperature',
          metricValue: '${panel.temperature.toStringAsFixed(1)} °C',
        ));
        continue; // temperature fault takes priority over power check
      }

      // Temperature warning
      if (panel.temperature >= _tempWarnThresholdC) {
        out.add(InsightModel(
          id: 'tempwarn_${panel.id}',
          title: '${panel.name} Elevated Temperature',
          description:
              '${panel.name} at ${panel.temperature.toStringAsFixed(1)} °C. '
              'Monitor closely — approaching thermal shutdown threshold '
              '(${_overheatThresholdC.toInt()} °C).',
          severity: InsightSeverity.warning,
          category: InsightCategory.fault,
          timestamp: DateTime.now(),
          requiresAction: false,
          metricLabel: 'Temperature',
          metricValue: '${panel.temperature.toStringAsFixed(1)} °C',
        ));
      }

      // Underperformance detection (only for active panels vs average)
      if (panel.isOn && avgPower > _activeThresholdW) {
        final ratio = panel.power / avgPower;
        if (ratio < _underperformRatio) {
          final pctBelow = ((1.0 - ratio) * 100).toStringAsFixed(0);
          out.add(InsightModel(
            id: 'underperf_${panel.id}',
            title: '${panel.name} Underperforming',
            description:
                '${panel.name} output is $pctBelow % below system average '
                '(${panel.power.toStringAsFixed(1)} W vs '
                '${avgPower.toStringAsFixed(1)} W avg). '
                'Possible partial shading, soiling, or connector degradation.',
            severity: InsightSeverity.warning,
            category: InsightCategory.performance,
            timestamp: DateTime.now(),
            requiresAction: false,
            metricLabel: 'Output vs avg',
            metricValue:
                '${panel.power.toStringAsFixed(0)} W / ${avgPower.toStringAsFixed(0)} W',
          ));
        }
      }
    }
  }

  // ── Rule 2: System efficiency ─────────────────────────────────────────────

  void _detectSystemEfficiency(SystemModel system, List<InsightModel> out) {
    if (!system.isConnected) return;
    if (system.systemEfficiency < 1.0) return; // avoid noise when system is off
    if (system.systemEfficiency < _efficiencyThreshold) {
      out.add(InsightModel(
        id: 'low_efficiency',
        title: 'System Efficiency Below Threshold',
        description:
            'Overall system efficiency is ${system.systemEfficiency.toStringAsFixed(1)} % '
            '(target ≥ ${_efficiencyThreshold.toInt()} %). '
            'Check MPPT tuning, wiring resistance, and inverter operating point.',
        severity: InsightSeverity.warning,
        category: InsightCategory.optimization,
        timestamp: DateTime.now(),
        requiresAction: false,
        metricLabel: 'Efficiency',
        metricValue: '${system.systemEfficiency.toStringAsFixed(1)} %',
      ));
    }
  }

  // ── Rule 3: AUTO mode suggestion ─────────────────────────────────────────

  void _detectModeSuggestion(SystemModel system, List<InsightModel> out) {
    if (system.batterySOC >= _highSocThreshold &&
        system.mode == AppConstants.modeManual) {
      out.add(InsightModel(
        id: 'auto_mode_suggestion',
        title: 'Switch to AUTO Mode',
        description:
            'Battery SOC is ${system.batterySOC.toStringAsFixed(0)} % — '
            'near full capacity. Switching to AUTO (MPPT) will optimise '
            'charging cycles, prevent overcharge, and maximise lifetime.',
        severity: InsightSeverity.info,
        category: InsightCategory.optimization,
        timestamp: DateTime.now(),
        requiresAction: false,
        metricLabel: 'Battery SOC',
        metricValue: '${system.batterySOC.toStringAsFixed(0)} %',
      ));
    }
  }

  // ── Rule 4: Low production vs irradiance expectation ─────────────────────

  void _detectLowProduction(SystemModel system, List<InsightModel> out) {
    if (!system.isConnected || !system.masterOn) return;
    final activePanelCount =
        system.panels.where((p) => p.isOn).length;
    if (activePanelCount == 0) return;

    final ratedTotal = activePanelCount * PanelModel.ratedPowerW;
    final fraction = ratedTotal > 0 ? system.totalPvPower / ratedTotal : 0.0;

    if (fraction < _lowProductionFraction && system.totalPvPower < 10) {
      out.add(InsightModel(
        id: 'low_production',
        title: 'Low PV Production',
        description:
            'Array generating ${system.totalPvPower.toStringAsFixed(1)} W — '
            '${(fraction * 100).toStringAsFixed(0)} % of rated capacity. '
            'Likely cause: low irradiance (cloud cover, early morning / late evening), '
            'or soiling on the array surface.',
        severity: InsightSeverity.info,
        category: InsightCategory.forecast,
        timestamp: DateTime.now(),
        requiresAction: false,
        metricLabel: 'PV Output',
        metricValue: '${system.totalPvPower.toStringAsFixed(1)} W',
      ));
    }
  }

  // ── Rule 5: Battery state ─────────────────────────────────────────────────

  void _detectBatteryState(SystemModel system, List<InsightModel> out) {
    if (!system.isConnected) return;
    if (system.batterySOC < _lowSocThreshold) {
      out.add(InsightModel(
        id: 'low_battery',
        title: 'Low Battery State of Charge',
        description:
            'Battery SOC at ${system.batterySOC.toStringAsFixed(0)} % — '
            'below safe operating threshold (${_lowSocThreshold.toInt()} %). '
            'Reduce load or ensure PV input is maximised.',
        severity: InsightSeverity.warning,
        category: InsightCategory.fault,
        timestamp: DateTime.now(),
        requiresAction: true,
        metricLabel: 'SOC',
        metricValue: '${system.batterySOC.toStringAsFixed(0)} %',
      ));
    }
  }

  // ── Rule 6: System fault ──────────────────────────────────────────────────

  void _detectFaultCondition(SystemModel system, List<InsightModel> out) {
    if (system.status == AppConstants.systemFault) {
      out.add(InsightModel(
        id: 'system_fault',
        title: 'System Fault Active',
        description:
            '${system.faultCount} panel fault(s) detected. '
            'Manual control is locked by safety interlock. '
            'Inspect fault panels, clear condition, then resume operations.',
        severity: InsightSeverity.critical,
        category: InsightCategory.fault,
        timestamp: DateTime.now(),
        requiresAction: true,
        metricLabel: 'Fault panels',
        metricValue: '${system.faultCount}',
      ));
    }
  }

  // ── Forecast: linear regression over rolling power history ───────────────

  /// Returns a forecast insight when there are enough samples and a meaningful
  /// trend is detectable.
  ///
  /// Algorithm:
  ///   1. Build (t_i, power_i) dataset where t is seconds since first sample.
  ///   2. Compute ordinary least-squares slope β₁ = Σ((t-t̄)(y-ȳ)) / Σ((t-t̄)²).
  ///   3. Project 10 minutes ahead: Δpower = β₁ × 600.
  ///   4. Only surface the insight when |Δpower| > 50 W (noise floor).
  InsightModel? _buildForecastInsight() {
    if (_history.length < 6) return null; // need at least 6 readings (~6 s)

    final t0 = _history.first.ts.millisecondsSinceEpoch / 1000.0;
    final xs = _history.map((s) => s.ts.millisecondsSinceEpoch / 1000.0 - t0).toList();
    final ys = _history.map((s) => s.powerW).toList();

    final n = xs.length;
    final xMean = xs.fold(0.0, (a, b) => a + b) / n;
    final yMean = ys.fold(0.0, (a, b) => a + b) / n;

    double num = 0, den = 0;
    for (var i = 0; i < n; i++) {
      num += (xs[i] - xMean) * (ys[i] - yMean);
      den += (xs[i] - xMean) * (xs[i] - xMean);
    }

    if (den < 1e-6) return null; // no time spread yet
    final slope = num / den; // W/s
    final delta10min = slope * 600; // project 10 minutes

    const noiseFloor = 50.0;
    if (delta10min.abs() < noiseFloor) return null;

    final currentPower = ys.last;
    final projectedPower = math.max(0, currentPower + delta10min);
    final direction = delta10min < 0 ? 'drop' : 'rise';
    final absChange = delta10min.abs().toStringAsFixed(0);

    return InsightModel(
      id: 'forecast_10min',
      title: 'Generation Trend: 10-Minute Forecast',
      description:
          'Based on ${_history.length} recent readings, generation is trending '
          '${delta10min < 0 ? 'downward' : 'upward'} at '
          '${(slope * 60).abs().toStringAsFixed(1)} W/min. '
          'Projected output in 10 min: ~${projectedPower.toStringAsFixed(0)} W '
          '($direction of ~$absChange W from current ${currentPower.toStringAsFixed(0)} W).',
      severity: delta10min < -100
          ? InsightSeverity.warning
          : InsightSeverity.info,
      category: InsightCategory.forecast,
      timestamp: DateTime.now(),
      requiresAction: false,
      metricLabel: 'Projected 10 min',
      metricValue: '~${projectedPower.toStringAsFixed(0)} W',
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SECONDARY — generateNaturalLanguageSummary()
  // ─────────────────────────────────────────────────────────────────────────

  /// Generate a concise natural-language summary of the system state.
  ///
  /// Tries OpenAI first (if [openAiApiKey] is non-empty); falls back to a
  /// deterministic local summary on any error.  Never blocks the calling
  /// thread longer than [_openAiTimeout].
  ///
  /// Rate-limit: call at most once per [_openAiMinIntervalSeconds].
  ///
  /// NOTE: Pass your OpenAI key here — never store it in AppConstants or
  /// version control.  Inject via flutter_dotenv or similar.
  static const Duration _openAiTimeout = Duration(seconds: 5);
  static const int _openAiMinIntervalSeconds = 30;
  DateTime? _lastOpenAiCall;

  Future<String> generateNaturalLanguageSummary(
    SystemModel system, {
    String openAiApiKey = '',
    List<InsightModel> insights = const [],
  }) async {
    if (openAiApiKey.isNotEmpty) {
      final now = DateTime.now();
      if (_lastOpenAiCall == null ||
          now.difference(_lastOpenAiCall!).inSeconds >=
              _openAiMinIntervalSeconds) {
        try {
          final result = await _callOpenAi(system, insights, openAiApiKey)
              .timeout(_openAiTimeout);
          _lastOpenAiCall = now;
          return result;
        } catch (e) {
          debugPrint('[AiService] OpenAI failed, using local fallback: $e');
        }
      }
    }
    return _localSummary(system, insights);
  }

  /// OpenAI integration scaffold.
  ///
  /// Sends only summarised metrics — NOT the full telemetry object.
  /// Prompt is strictly constrained; max_tokens = 120.
  Future<String> _callOpenAi(
    SystemModel system,
    List<InsightModel> insights,
    String apiKey,
  ) async {
    // Lazy import to avoid bundling the http package at compile time
    // if OpenAI is never used.  Replace with your preferred HTTP client.
    final uri = Uri.parse('https://api.openai.com/v1/chat/completions');
    final condensed = {
      'pvPower': system.totalPvPower.toStringAsFixed(1),
      'efficiency': system.systemEfficiency.toStringAsFixed(1),
      'batterySoc': system.batterySOC.toStringAsFixed(0),
      'mode': system.mode,
      'status': system.status,
      'faults': system.faultCount,
      'activeInsights': insights.length,
      'criticalCount':
          insights.where((i) => i.severity == InsightSeverity.critical).length,
    };
    final prompt =
        'You are an industrial solar system AI assistant. '
        'Given this real-time data: $condensed — '
        'provide a 2-3 sentence operational summary. '
        'Be factual. Suggest one concrete action if needed. '
        'Do not fabricate data. Keep response under 100 words.';

    // ── Actual HTTP call (requires http package) ───────────────────────────
    // Uncomment this block and add `import 'package:http/http.dart' as http;`
    // and `import 'dart:convert';` at the top of this file when activating.
    //
    // final resp = await http.post(
    //   uri,
    //   headers: {
    //     'Authorization': 'Bearer $apiKey',
    //     'Content-Type': 'application/json',
    //   },
    //   body: jsonEncode({
    //     'model': 'gpt-4o-mini',
    //     'max_tokens': 120,
    //     'messages': [{'role': 'user', 'content': prompt}],
    //   }),
    // );
    // if (resp.statusCode == 200) {
    //   final body = jsonDecode(resp.body);
    //   return body['choices'][0]['message']['content'] as String;
    // }
    // throw Exception('OpenAI HTTP ${resp.statusCode}');

    // Scaffold placeholder — remove once HTTP block above is activated.
    debugPrint('[AiService] OpenAI scaffold: uri=$uri prompt=$prompt');
    throw UnimplementedError('Activate HTTP block to enable OpenAI integration');
  }

  /// Deterministic fallback summary — always available, zero latency.
  String _localSummary(SystemModel system, List<InsightModel> insights) {
    final criticals =
        insights.where((i) => i.severity == InsightSeverity.critical).length;
    final warnings =
        insights.where((i) => i.severity == InsightSeverity.warning).length;

    final parts = <String>[];

    if (criticals > 0) {
      parts.add('$criticals critical issue${criticals > 1 ? 's' : ''} require immediate attention.');
    }
    if (warnings > 0) {
      parts.add('$warnings warning${warnings > 1 ? 's' : ''} detected.');
    }

    parts.add(
        'System generating ${system.totalPvPower.toStringAsFixed(1)} W '
        'at ${system.systemEfficiency.toStringAsFixed(1)} % efficiency. '
        'Battery SOC: ${system.batterySOC.toStringAsFixed(0)} %.');

    if (criticals == 0 && warnings == 0) {
      parts.add('All systems nominal — no action required.');
    }

    return parts.join(' ');
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Internal: power history sample
// ─────────────────────────────────────────────────────────────────────────────

class _PowerSample {
  final DateTime ts;
  final double powerW;
  const _PowerSample(this.ts, this.powerW);
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/screens/ai_screen.dart'] = r"""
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

    // Feed latest power reading to the forecast engine on every rebuild.
    _ai.recordSample(system.totalPvPower);
    final insights = _ai.generateInsights(system);

    final criticals =
        insights.where((i) => i.severity == InsightSeverity.critical).length;
    final warnings =
        insights.where((i) => i.severity == InsightSeverity.warning).length;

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
            ...insights.map((i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InsightCard(insight: i, wide: isWide),
                )),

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
            child: const Icon(Icons.psychology_outlined,
                size: 24, color: AppColors.purple600),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Insights Engine',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate200)),
                const SizedBox(height: 2),
                Text(
                    'Model ${AppConstants.modelVersion}  ·  '
                    'Updated ${_ago(lastUpdated)}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.slate500)),
              ],
            ),
          ),
          // Severity badges
          if (criticalCount > 0)
            _Badge(criticalCount, AppColors.red500),
          if (warningCount > 0) ...[
            const SizedBox(width: 6),
            _Badge(warningCount, AppColors.amber),
          ],
          if (insightCount == 0)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.neonGreen.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text('ALL CLEAR',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.neonGreen,
                      letterSpacing: 0.8)),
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
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text('$count',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color)),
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
              const Text('AI Summary',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate500,
                      letterSpacing: 1.1)),
              const Spacer(),
              GestureDetector(
                onTap: loading ? null : onGenerate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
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
                              color: AppColors.purple600))
                      : const Text('Generate',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.purple600)),
                ),
              ),
            ],
          ),
          if (summary != null) ...[
            const SizedBox(height: 10),
            Text(summary!,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.slate300,
                    height: 1.5)),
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
    final ts = diff.inSeconds < 60 ? '${diff.inSeconds}s ago'
        : diff.inMinutes < 60 ? '${diff.inMinutes}m ago'
        : '${diff.inHours}h ago';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: _expanded
                ? color.withValues(alpha: 0.5)
                : AppColors.dark600),
      ),
      child: Column(
        children: [
          // ── Row ─────────────────────────────────────────────────────────
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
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
                              child: Text(ins.title,
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: ins.requiresAction
                                          ? color
                                          : AppColors.slate200)),
                            ),
                            if (ins.requiresAction)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('ACTION',
                                    style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: color,
                                        letterSpacing: 0.6)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            _Pill(catLabel, color.withValues(alpha: 0.15), color),
                            const SizedBox(width: 6),
                            _Pill(_severityLabel(ins.severity),
                                color.withValues(alpha: 0.10), color),
                            const Spacer(),
                            Text(ts,
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.slate600)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down,
                        size: 16, color: AppColors.slate600),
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
                  Divider(
                      color: AppColors.dark600, thickness: 1, height: 12),
                  Text(ins.description,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.slate400,
                          height: 1.55)),
                  if (ins.metricLabel != null && ins.metricValue != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: color.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${ins.metricLabel}: ',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.slate500)),
                              Text(ins.metricValue!,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: color)),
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
        InsightSeverity.warning  => AppColors.amber,
        InsightSeverity.info     => AppColors.cyan400,
      };

  static IconData _severityIcon(InsightSeverity s) => switch (s) {
        InsightSeverity.critical => Icons.emergency,
        InsightSeverity.warning  => Icons.warning_amber_outlined,
        InsightSeverity.info     => Icons.info_outline,
      };

  static String _severityLabel(InsightSeverity s) => switch (s) {
        InsightSeverity.critical => 'CRITICAL',
        InsightSeverity.warning  => 'WARNING',
        InsightSeverity.info     => 'INFO',
      };

  static String _categoryLabel(InsightCategory c) => switch (c) {
        InsightCategory.performance  => 'PERFORMANCE',
        InsightCategory.fault        => 'FAULT',
        InsightCategory.optimization => 'OPTIMIZATION',
        InsightCategory.forecast     => 'FORECAST',
      };
}

class _Pill extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const _Pill(this.text, this.bg, this.fg);

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: fg,
                letterSpacing: 0.5)),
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
            Icon(Icons.check_circle_outline,
                size: 36, color: AppColors.neonGreen),
            SizedBox(height: 12),
            Text('All Systems Nominal',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate300)),
            SizedBox(height: 4),
            Text('No anomalies or recommendations at this time.',
                style: TextStyle(fontSize: 12, color: AppColors.slate500)),
          ],
        ),
      );
}
"""

# ─────────────────────────────────────────────────────────────────────────────
# Write files
# ─────────────────────────────────────────────────────────────────────────────
for rel, content in FILES.items():
    full = os.path.join(BASE, rel)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, 'w') as f:
        f.write(content.lstrip('\n'))
    print(f'  wrote {rel} ({len(content)} chars)')

print('\nDone.')
