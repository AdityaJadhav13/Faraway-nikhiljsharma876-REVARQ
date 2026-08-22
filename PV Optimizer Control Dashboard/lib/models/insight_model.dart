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
