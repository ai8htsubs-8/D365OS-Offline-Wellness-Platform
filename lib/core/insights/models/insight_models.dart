import 'dart:convert';

import '../../database/models/model_helpers.dart';

enum InsightCategory {
  discipline,
  health,
  exercise,
  nutrition,
  appearance,
  recovery,
  smoking,
  journey,
  transformation,
  consistency,
}

enum InsightSeverity { info, low, medium, high, critical }

enum InsightTrend { improving, stable, declining }

final class Insight {
  const Insight({
    required this.title,
    required this.message,
    required this.category,
    required this.severity,
    required this.trend,
    this.priority = 1,
  });

  final String title;
  final String message;
  final InsightCategory category;
  final InsightSeverity severity;
  final InsightTrend trend;
  final int priority;

  factory Insight.fromJson(Map<String, Object?> json) {
    return Insight(
      title: json['title'] as String? ?? 'Insight',
      message: json['message'] as String? ?? '',
      category: _category(json['category'] as String?),
      severity: _severity(json['severity'] as String?),
      trend: _trend(json['trend'] as String?),
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'category': category.name,
    'severity': severity.name,
    'trend': trend.name,
    'priority': priority,
  };
}

final class InsightPattern {
  const InsightPattern({
    required this.identifier,
    required this.category,
    required this.severity,
    required this.trend,
    required this.message,
  });

  final String identifier;
  final InsightCategory category;
  final InsightSeverity severity;
  final InsightTrend trend;
  final String message;

  factory InsightPattern.fromJson(Map<String, Object?> json) {
    return InsightPattern(
      identifier: json['identifier'] as String? ?? 'insight_pattern',
      category: _category(json['category'] as String?),
      severity: _severity(json['severity'] as String?),
      trend: _trend(json['trend'] as String?),
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'category': category.name,
    'severity': severity.name,
    'trend': trend.name,
    'message': message,
  };
}

final class InsightPatternInput {
  const InsightPatternInput({
    this.disciplineScores = const <double>[],
    this.hydrationScores = const <double>[],
    this.recoveryScores = const <double>[],
    this.smokingCounts = const <double>[],
    this.workoutAdherenceScores = const <double>[],
    this.nutritionScores = const <double>[],
    this.appearanceScores = const <double>[],
    this.sleepScores = const <double>[],
    this.transformationScores = const <double>[],
    this.journeyConsistencyScores = const <double>[],
    this.movementScores = const <double>[],
  });

  final List<double> disciplineScores;
  final List<double> hydrationScores;
  final List<double> recoveryScores;
  final List<double> smokingCounts;
  final List<double> workoutAdherenceScores;
  final List<double> nutritionScores;
  final List<double> appearanceScores;
  final List<double> sleepScores;
  final List<double> transformationScores;
  final List<double> journeyConsistencyScores;
  final List<double> movementScores;
}

final class InsightRecommendation {
  const InsightRecommendation({
    required this.title,
    required this.message,
    required this.category,
    this.priority = 1,
  });

  final String title;
  final String message;
  final InsightCategory category;
  final int priority;

  factory InsightRecommendation.fromJson(Map<String, Object?> json) {
    return InsightRecommendation(
      title: json['title'] as String? ?? 'Recommendation',
      message: json['message'] as String? ?? '',
      category: _category(json['category'] as String?),
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'category': category.name,
    'priority': priority,
  };
}

final class InsightWarning {
  const InsightWarning({
    required this.title,
    required this.message,
    required this.category,
    required this.severity,
  });

  final String title;
  final String message;
  final InsightCategory category;
  final InsightSeverity severity;

  factory InsightWarning.fromJson(Map<String, Object?> json) {
    return InsightWarning(
      title: json['title'] as String? ?? 'Warning',
      message: json['message'] as String? ?? '',
      category: _category(json['category'] as String?),
      severity: _severity(json['severity'] as String?),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'category': category.name,
    'severity': severity.name,
  };
}

final class InsightSummary {
  const InsightSummary({
    required this.localDate,
    required this.sevenDayTrend,
    required this.thirtyDayTrend,
    required this.currentStreak,
    required this.message,
  });

  final String localDate;
  final InsightTrend sevenDayTrend;
  final InsightTrend thirtyDayTrend;
  final int currentStreak;
  final String message;

  factory InsightSummary.fromJson(Map<String, Object?> json) {
    return InsightSummary(
      localDate: json['localDate'] as String? ?? '',
      sevenDayTrend: _trend(json['sevenDayTrend'] as String?),
      thirtyDayTrend: _trend(json['thirtyDayTrend'] as String?),
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'localDate': localDate,
    'sevenDayTrend': sevenDayTrend.name,
    'thirtyDayTrend': thirtyDayTrend.name,
    'currentStreak': currentStreak,
    'message': message,
  };
}

final class InsightHistory {
  const InsightHistory({required this.snapshots});

  final List<InsightSnapshot> snapshots;

  InsightSnapshot? get latest => snapshots.isEmpty ? null : snapshots.last;
}

final class InsightSnapshot {
  const InsightSnapshot({
    this.id,
    required this.localDate,
    required this.insights,
    required this.patterns,
    required this.summary,
    required this.warnings,
    required this.recommendations,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String localDate;
  final List<Insight> insights;
  final List<InsightPattern> patterns;
  final InsightSummary summary;
  final List<InsightWarning> warnings;
  final List<InsightRecommendation> recommendations;
  final String? createdAt;
  final String? updatedAt;

  InsightCategory get topCategory {
    if (warnings.isNotEmpty) {
      return warnings.first.category;
    }
    if (insights.isNotEmpty) {
      return insights.first.category;
    }
    return InsightCategory.consistency;
  }

  InsightSeverity get topSeverity {
    final severities = <InsightSeverity>[
      ...warnings.map((item) => item.severity),
      ...insights.map((item) => item.severity),
    ];
    if (severities.isEmpty) {
      return InsightSeverity.info;
    }
    severities.sort(
      (left, right) => _severityRank(right).compareTo(_severityRank(left)),
    );
    return severities.first;
  }

  factory InsightSnapshot.fromMap(Map<String, Object?> map) {
    return InsightSnapshot(
      id: map['id'] as int?,
      localDate: map['snapshot_date']! as String,
      insights: _decodeInsights(map['insights_json'] as String?),
      patterns: _decodePatterns(map['patterns_json'] as String?),
      summary: InsightSummary.fromJson(
        _decodeObject(map['summary_json'] as String?),
      ),
      warnings: _decodeWarnings(map['warnings_json'] as String?),
      recommendations: _decodeRecommendations(
        map['recommendations_json'] as String?,
      ),
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'snapshot_date': localDate,
      'top_category': topCategory.name,
      'top_severity': topSeverity.name,
      'trend': summary.sevenDayTrend.name,
      'summary_message': summary.message,
      'insights_json': jsonEncode(
        insights.map((item) => item.toJson()).toList(growable: false),
      ),
      'patterns_json': jsonEncode(
        patterns.map((item) => item.toJson()).toList(growable: false),
      ),
      'summary_json': jsonEncode(summary.toJson()),
      'warnings_json': jsonEncode(
        warnings.map((item) => item.toJson()).toList(growable: false),
      ),
      'recommendations_json': jsonEncode(
        recommendations.map((item) => item.toJson()).toList(growable: false),
      ),
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }

  InsightSnapshot copyWith({int? id, String? updatedAt}) {
    return InsightSnapshot(
      id: id ?? this.id,
      localDate: localDate,
      insights: insights,
      patterns: patterns,
      summary: summary,
      warnings: warnings,
      recommendations: recommendations,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is InsightSnapshot && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}

Map<String, Object?> _decodeObject(String? value) {
  if (value == null || value.isEmpty) {
    return <String, Object?>{};
  }
  return (jsonDecode(value) as Map<String, dynamic>).cast<String, Object?>();
}

List<Insight> _decodeInsights(String? value) {
  if (value == null || value.isEmpty) {
    return const <Insight>[];
  }
  return List<Insight>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => Insight.fromJson(item.cast<String, Object?>()),
    ),
  );
}

List<InsightPattern> _decodePatterns(String? value) {
  if (value == null || value.isEmpty) {
    return const <InsightPattern>[];
  }
  return List<InsightPattern>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => InsightPattern.fromJson(item.cast<String, Object?>()),
    ),
  );
}

List<InsightWarning> _decodeWarnings(String? value) {
  if (value == null || value.isEmpty) {
    return const <InsightWarning>[];
  }
  return List<InsightWarning>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => InsightWarning.fromJson(item.cast<String, Object?>()),
    ),
  );
}

List<InsightRecommendation> _decodeRecommendations(String? value) {
  if (value == null || value.isEmpty) {
    return const <InsightRecommendation>[];
  }
  return List<InsightRecommendation>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => InsightRecommendation.fromJson(item.cast<String, Object?>()),
    ),
  );
}

InsightCategory _category(String? value) {
  return InsightCategory.values.firstWhere(
    (item) => item.name == value,
    orElse: () => InsightCategory.consistency,
  );
}

InsightSeverity _severity(String? value) {
  return InsightSeverity.values.firstWhere(
    (item) => item.name == value,
    orElse: () => InsightSeverity.info,
  );
}

InsightTrend _trend(String? value) {
  return InsightTrend.values.firstWhere(
    (item) => item.name == value,
    orElse: () => InsightTrend.stable,
  );
}

int _severityRank(InsightSeverity severity) {
  return switch (severity) {
    InsightSeverity.info => 0,
    InsightSeverity.low => 1,
    InsightSeverity.medium => 2,
    InsightSeverity.high => 3,
    InsightSeverity.critical => 4,
  };
}
