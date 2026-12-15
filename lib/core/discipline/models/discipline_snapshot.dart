import 'dart:convert';

import '../../database/models/model_helpers.dart';

final class DisciplineSnapshot {
  const DisciplineSnapshot({
    this.id,
    required this.date,
    required this.overallScore,
    required this.movementScore,
    required this.hydrationScore,
    required this.sleepScore,
    required this.nutritionScore,
    this.recoveryScore = 0,
    required this.appearanceScore,
    required this.smokingScore,
    required this.routineScore,
    required this.missionScore,
    required this.completionScore,
    required this.consistencyScore,
    required this.warnings,
    required this.recommendations,
    required this.nextPriority,
    required this.todaySuccess,
    required this.sevenDaySuccessRate,
    required this.thirtyDaySuccessRate,
    required this.currentStreak,
    required this.longestStreak,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String date;
  final double overallScore;
  final double movementScore;
  final double hydrationScore;
  final double sleepScore;
  final double nutritionScore;
  final double recoveryScore;
  final double appearanceScore;
  final double smokingScore;
  final double routineScore;
  final double missionScore;
  final double completionScore;
  final double consistencyScore;
  final List<String> warnings;
  final List<String> recommendations;
  final String nextPriority;
  final bool todaySuccess;
  final double sevenDaySuccessRate;
  final double thirtyDaySuccessRate;
  final int currentStreak;
  final int longestStreak;
  final String? createdAt;
  final String? updatedAt;

  factory DisciplineSnapshot.fromMap(Map<String, Object?> map) {
    return DisciplineSnapshot(
      id: map['id'] as int?,
      date: map['snapshot_date']! as String,
      overallScore: _double(map['overall_score']),
      movementScore: _double(map['movement_score']),
      hydrationScore: _double(map['hydration_score']),
      sleepScore: _double(map['sleep_score']),
      nutritionScore: _double(map['nutrition_score']),
      recoveryScore: _double(map['recovery_score']),
      appearanceScore: _double(map['appearance_score']),
      smokingScore: _double(map['smoking_score']),
      routineScore: _double(map['routine_score']),
      missionScore: _double(map['mission_score']),
      completionScore: _double(map['completion_score']),
      consistencyScore: _double(map['consistency_score']),
      warnings: _decodeList(map['warnings_json']! as String),
      recommendations: _decodeList(map['recommendations_json']! as String),
      nextPriority: map['next_priority']! as String,
      todaySuccess: (map['today_success']! as int) == 1,
      sevenDaySuccessRate: _double(map['seven_day_success_rate']),
      thirtyDaySuccessRate: _double(map['thirty_day_success_rate']),
      currentStreak: (map['current_streak']! as num).toInt(),
      longestStreak: (map['longest_streak']! as num).toInt(),
      createdAt: map['created_at'] as String?,
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'snapshot_date': date,
      'overall_score': overallScore,
      'movement_score': movementScore,
      'hydration_score': hydrationScore,
      'sleep_score': sleepScore,
      'nutrition_score': nutritionScore,
      'recovery_score': recoveryScore,
      'appearance_score': appearanceScore,
      'smoking_score': smokingScore,
      'routine_score': routineScore,
      'mission_score': missionScore,
      'completion_score': completionScore,
      'consistency_score': consistencyScore,
      'warnings_json': jsonEncode(warnings),
      'recommendations_json': jsonEncode(recommendations),
      'next_priority': nextPriority,
      'today_success': todaySuccess ? 1 : 0,
      'seven_day_success_rate': sevenDaySuccessRate,
      'thirty_day_success_rate': thirtyDaySuccessRate,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }

  DisciplineSnapshot copyWith({
    int? id,
    double? overallScore,
    double? recoveryScore,
    double? consistencyScore,
    bool? todaySuccess,
    double? sevenDaySuccessRate,
    double? thirtyDaySuccessRate,
    int? currentStreak,
    int? longestStreak,
    String? updatedAt,
  }) {
    return DisciplineSnapshot(
      id: id ?? this.id,
      date: date,
      overallScore: overallScore ?? this.overallScore,
      movementScore: movementScore,
      hydrationScore: hydrationScore,
      sleepScore: sleepScore,
      nutritionScore: nutritionScore,
      recoveryScore: recoveryScore ?? this.recoveryScore,
      appearanceScore: appearanceScore,
      smokingScore: smokingScore,
      routineScore: routineScore,
      missionScore: missionScore,
      completionScore: completionScore,
      consistencyScore: consistencyScore ?? this.consistencyScore,
      warnings: warnings,
      recommendations: recommendations,
      nextPriority: nextPriority,
      todaySuccess: todaySuccess ?? this.todaySuccess,
      sevenDaySuccessRate: sevenDaySuccessRate ?? this.sevenDaySuccessRate,
      thirtyDaySuccessRate: thirtyDaySuccessRate ?? this.thirtyDaySuccessRate,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DisciplineSnapshot && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}

final class DisciplineConsistency {
  const DisciplineConsistency({
    required this.todaySuccess,
    required this.sevenDaySuccessRate,
    required this.thirtyDaySuccessRate,
    required this.currentStreak,
    required this.longestStreak,
  });

  final bool todaySuccess;
  final double sevenDaySuccessRate;
  final double thirtyDaySuccessRate;
  final int currentStreak;
  final int longestStreak;

  double get score =>
      ((sevenDaySuccessRate * 0.4) +
          (thirtyDaySuccessRate * 0.35) +
          ((currentStreak.clamp(0, 7) / 7) * 0.25)) *
      100;
}

double _double(Object? value) => (value! as num).toDouble();

List<String> _decodeList(String value) {
  return List<String>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<String>(),
  );
}
