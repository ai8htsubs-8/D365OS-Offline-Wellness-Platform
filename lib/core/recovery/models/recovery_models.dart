import 'dart:convert';

import '../../database/models/model_helpers.dart';

enum RecoveryFactorType {
  sleep,
  hydration,
  workoutCompletion,
  workoutIntensity,
  nutrition,
  smoking,
  currentStreak,
  discipline,
  recoveryRoutine,
  appearance,
}

enum RecoveryTrend { rising, steady, falling }

enum RecoveryStatus { excellent, good, moderate, poor, critical }

final class RecoveryTarget {
  const RecoveryTarget({
    required this.type,
    required this.label,
    required this.target,
    required this.unit,
    required this.weight,
  });

  final RecoveryFactorType type;
  final String label;
  final double target;
  final String unit;
  final double weight;
}

final class RecoveryFactor {
  const RecoveryFactor({
    required this.type,
    required this.label,
    required this.score,
    required this.weight,
    required this.target,
    required this.actual,
    required this.unit,
    required this.message,
  });

  final RecoveryFactorType type;
  final String label;
  final double score;
  final double weight;
  final double target;
  final double actual;
  final String unit;
  final String message;

  factory RecoveryFactor.fromJson(Map<String, Object?> json) {
    return RecoveryFactor(
      type: _factorType(json['type'] as String?),
      label: json['label'] as String? ?? 'Recovery factor',
      score: _double(json['score']),
      weight: _double(json['weight']),
      target: _double(json['target']),
      actual: _double(json['actual']),
      unit: json['unit'] as String? ?? 'score',
      message: json['message'] as String? ?? '',
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'type': type.name,
    'label': label,
    'score': score,
    'weight': weight,
    'target': target,
    'actual': actual,
    'unit': unit,
    'message': message,
  };
}

final class RecoveryScore {
  const RecoveryScore({
    required this.overall,
    required this.readiness,
    required this.risk,
    required this.consistency,
    required this.momentum,
    required this.sleep,
    required this.hydration,
    required this.workoutCompletion,
    required this.workoutIntensity,
    required this.nutrition,
    required this.smoking,
    required this.currentStreak,
    required this.discipline,
    required this.recoveryRoutine,
    required this.appearance,
  });

  final double overall;
  final double readiness;
  final double risk;
  final double consistency;
  final double momentum;
  final double sleep;
  final double hydration;
  final double workoutCompletion;
  final double workoutIntensity;
  final double nutrition;
  final double smoking;
  final double currentStreak;
  final double discipline;
  final double recoveryRoutine;
  final double appearance;

  factory RecoveryScore.fromJson(Map<String, Object?> json) {
    return RecoveryScore(
      overall: _double(json['overall']),
      readiness: _double(json['readiness']),
      risk: _double(json['risk']),
      consistency: _double(json['consistency']),
      momentum: _double(json['momentum']),
      sleep: _double(json['sleep']),
      hydration: _double(json['hydration']),
      workoutCompletion: _double(json['workoutCompletion']),
      workoutIntensity: _double(json['workoutIntensity']),
      nutrition: _double(json['nutrition']),
      smoking: _double(json['smoking']),
      currentStreak: _double(json['currentStreak']),
      discipline: _double(json['discipline']),
      recoveryRoutine: _double(json['recoveryRoutine']),
      appearance: _double(json['appearance']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'overall': overall,
    'readiness': readiness,
    'risk': risk,
    'consistency': consistency,
    'momentum': momentum,
    'sleep': sleep,
    'hydration': hydration,
    'workoutCompletion': workoutCompletion,
    'workoutIntensity': workoutIntensity,
    'nutrition': nutrition,
    'smoking': smoking,
    'currentStreak': currentStreak,
    'discipline': discipline,
    'recoveryRoutine': recoveryRoutine,
    'appearance': appearance,
  };
}

final class RecoveryReadiness {
  const RecoveryReadiness({
    required this.score,
    required this.status,
    required this.message,
    required this.downgradeWorkoutIntensity,
  });

  final double score;
  final RecoveryStatus status;
  final String message;
  final bool downgradeWorkoutIntensity;

  factory RecoveryReadiness.fromJson(Map<String, Object?> json) {
    return RecoveryReadiness(
      score: _double(json['score']),
      status: _status(json['status'] as String?),
      message: json['message'] as String? ?? '',
      downgradeWorkoutIntensity:
          (json['downgradeWorkoutIntensity'] as bool?) ?? false,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'score': score,
    'status': status.name,
    'message': message,
    'downgradeWorkoutIntensity': downgradeWorkoutIntensity,
  };
}

final class RecoveryRecommendation {
  const RecoveryRecommendation({
    required this.title,
    required this.message,
    this.priority = 1,
    this.factor,
    this.source = 'recovery',
  });

  final String title;
  final String message;
  final int priority;
  final RecoveryFactorType? factor;
  final String source;

  factory RecoveryRecommendation.fromJson(Map<String, Object?> json) {
    final factorName = json['factor'] as String?;
    return RecoveryRecommendation(
      title: json['title'] as String? ?? 'Recovery',
      message: json['message'] as String? ?? '',
      priority: (json['priority'] as num?)?.toInt() ?? 1,
      factor: factorName == null ? null : _factorType(factorName),
      source: json['source'] as String? ?? 'recovery',
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'priority': priority,
    'factor': factor?.name,
    'source': source,
  };
}

final class RecoveryWarning {
  const RecoveryWarning({
    required this.title,
    required this.message,
    this.priority = 1,
    this.factor,
    this.source = 'recovery',
  });

  final String title;
  final String message;
  final int priority;
  final RecoveryFactorType? factor;
  final String source;

  factory RecoveryWarning.fromJson(Map<String, Object?> json) {
    final factorName = json['factor'] as String?;
    return RecoveryWarning(
      title: json['title'] as String? ?? 'Recovery warning',
      message: json['message'] as String? ?? '',
      priority: (json['priority'] as num?)?.toInt() ?? 1,
      factor: factorName == null ? null : _factorType(factorName),
      source: json['source'] as String? ?? 'recovery',
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'message': message,
    'priority': priority,
    'factor': factor?.name,
    'source': source,
  };
}

final class RecoveryPlanningGuidance {
  const RecoveryPlanningGuidance({
    required this.shouldDowngradeWorkoutIntensity,
    required this.message,
  });

  final bool shouldDowngradeWorkoutIntensity;
  final String message;
}

final class RecoveryHistory {
  const RecoveryHistory({required this.snapshots});

  final List<RecoverySnapshot> snapshots;

  double get averageScore {
    if (snapshots.isEmpty) {
      return 0;
    }
    final total = snapshots.fold<double>(
      0,
      (sum, snapshot) => sum + snapshot.score.overall,
    );
    return total / snapshots.length;
  }

  RecoveryTrend trendFor(double currentScore) {
    if (snapshots.isEmpty) {
      return RecoveryTrend.steady;
    }
    final delta = currentScore - averageScore;
    if (delta >= 5) {
      return RecoveryTrend.rising;
    }
    if (delta <= -5) {
      return RecoveryTrend.falling;
    }
    return RecoveryTrend.steady;
  }
}

final class RecoverySnapshot {
  const RecoverySnapshot({
    this.id,
    required this.localDate,
    required this.score,
    required this.readiness,
    required this.status,
    required this.category,
    required this.factors,
    required this.warnings,
    required this.recommendations,
    required this.nextRecoveryAction,
    required this.trend,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String localDate;
  final RecoveryScore score;
  final RecoveryReadiness readiness;
  final RecoveryStatus status;
  final RecoveryStatus category;
  final List<RecoveryFactor> factors;
  final List<RecoveryWarning> warnings;
  final List<RecoveryRecommendation> recommendations;
  final String nextRecoveryAction;
  final RecoveryTrend trend;
  final String? createdAt;
  final String? updatedAt;

  RecoveryFactor factor(RecoveryFactorType type) {
    return factors.firstWhere(
      (item) => item.type == type,
      orElse: () => RecoveryFactor(
        type: type,
        label: type.name,
        score: 0,
        weight: 0,
        target: 0,
        actual: 0,
        unit: 'score',
        message: 'No recovery factor recorded.',
      ),
    );
  }

  factory RecoverySnapshot.fromMap(Map<String, Object?> map) {
    final score = RecoveryScore.fromJson(_decodeObject(map['score_json']));
    final readiness = RecoveryReadiness.fromJson(
      _decodeObject(map['readiness_json']),
    );
    return RecoverySnapshot(
      id: map['id'] as int?,
      localDate: map['snapshot_date']! as String,
      score: score,
      readiness: readiness,
      status: _status(map['status'] as String?),
      category: _status(map['category'] as String?),
      factors: _decodeFactors(map['factors_json'] as String?),
      warnings: _decodeWarnings(map['warnings_json'] as String?),
      recommendations: _decodeRecommendations(
        map['recommendations_json'] as String?,
      ),
      nextRecoveryAction: map['next_recovery_action'] as String? ?? '',
      trend: _trend(map['trend'] as String?),
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'snapshot_date': localDate,
      'recovery_score': score.overall,
      'readiness_score': score.readiness,
      'risk_score': score.risk,
      'consistency_score': score.consistency,
      'momentum_score': score.momentum,
      'trend': trend.name,
      'status': status.name,
      'category': category.name,
      'next_recovery_action': nextRecoveryAction,
      'score_json': jsonEncode(score.toJson()),
      'readiness_json': jsonEncode(readiness.toJson()),
      'factors_json': jsonEncode(
        factors.map((item) => item.toJson()).toList(growable: false),
      ),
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

  RecoverySnapshot copyWith({int? id, String? updatedAt}) {
    return RecoverySnapshot(
      id: id ?? this.id,
      localDate: localDate,
      score: score,
      readiness: readiness,
      status: status,
      category: category,
      factors: factors,
      warnings: warnings,
      recommendations: recommendations,
      nextRecoveryAction: nextRecoveryAction,
      trend: trend,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RecoverySnapshot && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}

Map<String, Object?> _decodeObject(Object? value) {
  if (value == null) {
    return <String, Object?>{};
  }
  return (jsonDecode(value as String) as Map<String, dynamic>)
      .cast<String, Object?>();
}

List<RecoveryFactor> _decodeFactors(String? value) {
  if (value == null || value.isEmpty) {
    return const <RecoveryFactor>[];
  }
  return List<RecoveryFactor>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => RecoveryFactor.fromJson(item.cast<String, Object?>()),
    ),
  );
}

List<RecoveryWarning> _decodeWarnings(String? value) {
  if (value == null || value.isEmpty) {
    return const <RecoveryWarning>[];
  }
  return List<RecoveryWarning>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => RecoveryWarning.fromJson(item.cast<String, Object?>()),
    ),
  );
}

List<RecoveryRecommendation> _decodeRecommendations(String? value) {
  if (value == null || value.isEmpty) {
    return const <RecoveryRecommendation>[];
  }
  return List<RecoveryRecommendation>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<Map<String, dynamic>>().map(
      (item) => RecoveryRecommendation.fromJson(item.cast<String, Object?>()),
    ),
  );
}

RecoveryFactorType _factorType(String? value) {
  return RecoveryFactorType.values.firstWhere(
    (item) => item.name == value,
    orElse: () => RecoveryFactorType.sleep,
  );
}

RecoveryStatus _status(String? value) {
  return RecoveryStatus.values.firstWhere(
    (item) => item.name == value,
    orElse: () => RecoveryStatus.moderate,
  );
}

RecoveryTrend _trend(String? value) {
  return RecoveryTrend.values.firstWhere(
    (item) => item.name == value,
    orElse: () => RecoveryTrend.steady,
  );
}

double _double(Object? value) => ((value as num?) ?? 0).toDouble();
