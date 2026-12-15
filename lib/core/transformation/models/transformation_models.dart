import 'dart:convert';

import '../../database/models/model_helpers.dart';

enum TransformationRiskLevel { low, moderate, high, critical }

enum TransformationTrend { rising, steady, falling }

final class TransformationScore {
  const TransformationScore({
    required this.overall,
    required this.discipline,
    required this.health,
    required this.exercise,
    required this.nutrition,
    required this.recovery,
    required this.appearance,
    required this.adherence,
    required this.momentum,
    required this.readiness,
  });

  final double overall;
  final double discipline;
  final double health;
  final double exercise;
  final double nutrition;
  final double recovery;
  final double appearance;
  final double adherence;
  final double momentum;
  final double readiness;
}

final class TransformationSignal {
  const TransformationSignal({
    required this.title,
    required this.message,
    required this.source,
    this.priority = 1,
  });

  final String title;
  final String message;
  final String source;
  final int priority;

  factory TransformationSignal.fromJson(Map<String, Object?> json) {
    return TransformationSignal(
      title: json['title'] as String? ?? 'Signal',
      message: json['message'] as String? ?? '',
      source: json['source'] as String? ?? 'transformation',
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'source': source,
    'priority': priority,
  };
}

final class TransformationRecommendation {
  const TransformationRecommendation({
    required this.title,
    required this.message,
    required this.priority,
  });

  final String title;
  final String message;
  final int priority;

  factory TransformationRecommendation.fromJson(Map<String, Object?> json) {
    return TransformationRecommendation(
      title: json['title'] as String? ?? 'Recommendation',
      message: json['message'] as String? ?? '',
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'priority': priority,
  };
}

final class TransformationRisk {
  const TransformationRisk({
    required this.level,
    required this.label,
    required this.message,
  });

  final TransformationRiskLevel level;
  final String label;
  final String message;

  factory TransformationRisk.fromJson(Map<String, Object?> json) {
    final levelName = json['level'] as String? ?? 'moderate';
    final level = TransformationRiskLevel.values.firstWhere(
      (item) => item.name == levelName,
      orElse: () => TransformationRiskLevel.moderate,
    );
    return TransformationRisk(
      level: level,
      label: json['label'] as String? ?? _riskLabel(level),
      message: json['message'] as String? ?? _riskMessage(level),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'level': level.name,
    'label': label,
    'message': message,
  };
}

final class TransformationMomentum {
  const TransformationMomentum({
    required this.score,
    required this.trend,
    required this.weeklyAverage,
    required this.delta,
  });

  final double score;
  final TransformationTrend trend;
  final double weeklyAverage;
  final double delta;
}

final class TransformationReadiness {
  const TransformationReadiness({
    required this.score,
    required this.recoveryScore,
    required this.message,
  });

  final double score;
  final double recoveryScore;
  final String message;
}

final class TransformationNextAction {
  const TransformationNextAction({
    required this.title,
    required this.description,
    required this.source,
    required this.priority,
  });

  final String title;
  final String description;
  final String source;
  final int priority;

  factory TransformationNextAction.fromJson(Map<String, Object?> json) {
    return TransformationNextAction(
      title: json['title'] as String? ?? 'Maintain discipline',
      description: json['description'] as String? ?? '',
      source: json['source'] as String? ?? 'transformation',
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'description': description,
    'source': source,
    'priority': priority,
  };
}

final class TransformationSnapshot {
  const TransformationSnapshot({
    this.id,
    required this.date,
    required this.overallTransformationScore,
    required this.disciplineScore,
    required this.healthScore,
    required this.exerciseScore,
    required this.nutritionScore,
    required this.recoveryScore,
    required this.appearanceScore,
    required this.adherenceScore,
    required this.momentumScore,
    required this.readinessScore,
    required this.riskLevel,
    required this.nextBestAction,
    required this.warnings,
    required this.recommendations,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String date;
  final double overallTransformationScore;
  final double disciplineScore;
  final double healthScore;
  final double exerciseScore;
  final double nutritionScore;
  final double recoveryScore;
  final double appearanceScore;
  final double adherenceScore;
  final double momentumScore;
  final double readinessScore;
  final TransformationRisk riskLevel;
  final TransformationNextAction nextBestAction;
  final List<TransformationSignal> warnings;
  final List<TransformationRecommendation> recommendations;
  final String? createdAt;
  final String? updatedAt;

  factory TransformationSnapshot.fromMap(Map<String, Object?> map) {
    return TransformationSnapshot(
      id: map['id'] as int?,
      date: map['snapshot_date']! as String,
      overallTransformationScore: _double(map['overall_transformation_score']),
      disciplineScore: _double(map['discipline_score']),
      healthScore: _double(map['health_score']),
      exerciseScore: _double(map['exercise_score']),
      nutritionScore: _double(map['nutrition_score']),
      recoveryScore: _double(map['recovery_score']),
      appearanceScore: _double(map['appearance_score']),
      adherenceScore: _double(map['adherence_score']),
      momentumScore: _double(map['momentum_score']),
      readinessScore: _double(map['readiness_score']),
      riskLevel: _riskFromMap(map),
      nextBestAction: TransformationNextAction.fromJson(
        _decodeObject(map['next_best_action_json'] as String?),
      ),
      warnings: _decodeSignals(map['warnings_json'] as String?),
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
      'snapshot_date': date,
      'overall_transformation_score': overallTransformationScore,
      'discipline_score': disciplineScore,
      'health_score': healthScore,
      'exercise_score': exerciseScore,
      'nutrition_score': nutritionScore,
      'recovery_score': recoveryScore,
      'appearance_score': appearanceScore,
      'adherence_score': adherenceScore,
      'momentum_score': momentumScore,
      'readiness_score': readinessScore,
      'risk_level': riskLevel.level.name,
      'risk_json': jsonEncode(riskLevel.toJson()),
      'next_best_action_json': jsonEncode(nextBestAction.toJson()),
      'warnings_json': jsonEncode(
        warnings.map((warning) => warning.toJson()).toList(growable: false),
      ),
      'recommendations_json': jsonEncode(
        recommendations
            .map((recommendation) => recommendation.toJson())
            .toList(growable: false),
      ),
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }

  TransformationSnapshot copyWith({int? id, String? updatedAt}) {
    return TransformationSnapshot(
      id: id ?? this.id,
      date: date,
      overallTransformationScore: overallTransformationScore,
      disciplineScore: disciplineScore,
      healthScore: healthScore,
      exerciseScore: exerciseScore,
      nutritionScore: nutritionScore,
      recoveryScore: recoveryScore,
      appearanceScore: appearanceScore,
      adherenceScore: adherenceScore,
      momentumScore: momentumScore,
      readinessScore: readinessScore,
      riskLevel: riskLevel,
      nextBestAction: nextBestAction,
      warnings: warnings,
      recommendations: recommendations,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

double _double(Object? value) => (value! as num).toDouble();

TransformationRisk _riskFromMap(Map<String, Object?> map) {
  final riskJson = map['risk_json'] as String?;
  if (riskJson != null && riskJson.isNotEmpty) {
    return TransformationRisk.fromJson(_decodeObject(riskJson));
  }
  final level = TransformationRiskLevel.values.firstWhere(
    (item) => item.name == (map['risk_level'] as String? ?? ''),
    orElse: () => TransformationRiskLevel.moderate,
  );
  return TransformationRisk(
    level: level,
    label: _riskLabel(level),
    message: _riskMessage(level),
  );
}

Map<String, Object?> _decodeObject(String? value) {
  if (value == null || value.isEmpty) {
    return <String, Object?>{};
  }
  return (jsonDecode(value) as Map<String, dynamic>).cast<String, Object?>();
}

List<TransformationSignal> _decodeSignals(String? value) {
  if (value == null || value.isEmpty) {
    return const <TransformationSignal>[];
  }
  return List<TransformationSignal>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => TransformationSignal.fromJson(item),
    ),
  );
}

List<TransformationRecommendation> _decodeRecommendations(String? value) {
  if (value == null || value.isEmpty) {
    return const <TransformationRecommendation>[];
  }
  return List<TransformationRecommendation>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => TransformationRecommendation.fromJson(item),
    ),
  );
}

String _riskLabel(TransformationRiskLevel level) {
  return switch (level) {
    TransformationRiskLevel.low => 'Low',
    TransformationRiskLevel.moderate => 'Moderate',
    TransformationRiskLevel.high => 'High',
    TransformationRiskLevel.critical => 'Critical',
  };
}

String _riskMessage(TransformationRiskLevel level) {
  return switch (level) {
    TransformationRiskLevel.low => 'Transformation signals are stable.',
    TransformationRiskLevel.moderate =>
      'One or more transformation signals needs attention.',
    TransformationRiskLevel.high =>
      'Readiness or adherence is materially behind today.',
    TransformationRiskLevel.critical =>
      'Multiple daily foundations are missing and require immediate reset.',
  };
}
