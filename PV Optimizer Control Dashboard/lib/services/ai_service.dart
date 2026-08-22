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
