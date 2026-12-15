import 'dart:convert';

import '../../database/models/model_helpers.dart';

enum BodyPart {
  chest,
  back,
  shoulders,
  arms,
  legs,
  core,
  cardio,
  mobility,
  recovery,
}

enum ExerciseModality { strength, cardio, mobility, recovery }

enum WorkoutSessionStatus { planned, active, completed, skipped }

enum RecoveryStatus { ready, light, recovery }

final class ExerciseDefinition {
  const ExerciseDefinition({
    required this.identifier,
    required this.name,
    required this.primaryBodyPart,
    required this.modality,
    required this.met,
    this.secondaryBodyParts = const <BodyPart>[],
    this.defaultSets = 1,
    this.defaultReps,
    this.defaultDurationSeconds,
    this.equipment,
  });

  final String identifier;
  final String name;
  final BodyPart primaryBodyPart;
  final List<BodyPart> secondaryBodyParts;
  final ExerciseModality modality;
  final double met;
  final int defaultSets;
  final int? defaultReps;
  final int? defaultDurationSeconds;
  final String? equipment;
}

final class ExerciseSet {
  const ExerciseSet({
    required this.exercise,
    required this.sets,
    this.reps,
    this.durationSeconds,
    this.restSeconds = 60,
    this.weightKg,
    this.distanceKm,
  });

  final ExerciseDefinition exercise;
  final int sets;
  final int? reps;
  final int? durationSeconds;
  final int restSeconds;
  final double? weightKg;
  final double? distanceKm;
}

final class ExerciseGroup {
  const ExerciseGroup({
    required this.title,
    required this.primaryBodyPart,
    required this.sets,
  });

  final String title;
  final BodyPart primaryBodyPart;
  final List<ExerciseSet> sets;
}

final class WorkoutPlan {
  const WorkoutPlan({
    this.id,
    required this.identifier,
    required this.title,
    required this.description,
    required this.goal,
    required this.exerciseGroups,
    required this.estimatedDurationMinutes,
    required this.difficultyLevel,
    required this.recoveryStatus,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String identifier;
  final String title;
  final String description;
  final String goal;
  final List<ExerciseGroup> exerciseGroups;
  final int estimatedDurationMinutes;
  final int difficultyLevel;
  final RecoveryStatus recoveryStatus;
  final String? createdAt;
  final String? updatedAt;

  int get totalExercises =>
      exerciseGroups.fold<int>(0, (sum, group) => sum + group.sets.length);

  WorkoutPlan copyWith({int? id, String? createdAt, String? updatedAt}) {
    return WorkoutPlan(
      id: id ?? this.id,
      identifier: identifier,
      title: title,
      description: description,
      goal: goal,
      exerciseGroups: exerciseGroups,
      estimatedDurationMinutes: estimatedDurationMinutes,
      difficultyLevel: difficultyLevel,
      recoveryStatus: recoveryStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toPlanMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'identifier': identifier,
      'title': title,
      'description': description,
      'goal': goal,
      'estimated_duration_minutes': estimatedDurationMinutes,
      'difficulty_level': difficultyLevel,
      'recovery_status': recoveryStatus.name,
      'groups_json': jsonEncode(
        exerciseGroups
            .map(
              (group) => <String, Object?>{
                'title': group.title,
                'primaryBodyPart': group.primaryBodyPart.name,
                'sets': group.sets
                    .map(
                      (set) => <String, Object?>{
                        'exerciseIdentifier': set.exercise.identifier,
                        'sets': set.sets,
                        'reps': set.reps,
                        'durationSeconds': set.durationSeconds,
                        'restSeconds': set.restSeconds,
                        'weightKg': set.weightKg,
                        'distanceKm': set.distanceKm,
                      },
                    )
                    .toList(growable: false),
              },
            )
            .toList(growable: false),
      ),
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }
}

final class ExerciseRecord {
  const ExerciseRecord({
    this.id,
    this.sessionId,
    required this.exercise,
    required this.groupTitle,
    required this.setIndex,
    required this.plannedSets,
    this.plannedReps,
    this.durationSeconds,
    this.distanceKm,
    this.weightKg,
    required this.completed,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final int? sessionId;
  final ExerciseDefinition exercise;
  final String groupTitle;
  final int setIndex;
  final int plannedSets;
  final int? plannedReps;
  final int? durationSeconds;
  final double? distanceKm;
  final double? weightKg;
  final bool completed;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  ExerciseRecord copyWith({
    int? id,
    int? sessionId,
    bool? completed,
    String? updatedAt,
  }) {
    return ExerciseRecord(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exercise: exercise,
      groupTitle: groupTitle,
      setIndex: setIndex,
      plannedSets: plannedSets,
      plannedReps: plannedReps,
      durationSeconds: durationSeconds,
      distanceKm: distanceKm,
      weightKg: weightKg,
      completed: completed ?? this.completed,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    final now = utcNowIso();
    return <String, Object?>{
      'id': id,
      'workout_session_id': sessionId,
      'exercise_name': exercise.name,
      'exercise_identifier': exercise.identifier,
      'group_title': groupTitle,
      'body_part': exercise.primaryBodyPart.name,
      'set_index': setIndex,
      'sets': plannedSets,
      'reps': plannedReps ?? 0,
      'weight_kg': weightKg,
      'duration_seconds': durationSeconds,
      'distance_km': distanceKm,
      'completed': completed ? 1 : 0,
      'notes': notes,
      'created_at': createdAt ?? now,
      'updated_at': updatedAt ?? now,
    };
  }
}

final class WorkoutSummary {
  const WorkoutSummary({
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.estimatedSteps,
    required this.estimatedDistanceKm,
    required this.totalExercises,
    required this.completedExercises,
  });

  final int durationMinutes;
  final double estimatedCalories;
  final int estimatedSteps;
  final double estimatedDistanceKm;
  final int totalExercises;
  final int completedExercises;

  Map<String, Object?> toJson() => <String, Object?>{
    'durationMinutes': durationMinutes,
    'estimatedCalories': estimatedCalories,
    'estimatedSteps': estimatedSteps,
    'estimatedDistanceKm': estimatedDistanceKm,
    'totalExercises': totalExercises,
    'completedExercises': completedExercises,
  };

  factory WorkoutSummary.fromJson(Map<String, Object?> json) {
    return WorkoutSummary(
      durationMinutes: (json['durationMinutes']! as num).toInt(),
      estimatedCalories: (json['estimatedCalories']! as num).toDouble(),
      estimatedSteps: (json['estimatedSteps']! as num).toInt(),
      estimatedDistanceKm: (json['estimatedDistanceKm']! as num).toDouble(),
      totalExercises: (json['totalExercises']! as num).toInt(),
      completedExercises: (json['completedExercises']! as num).toInt(),
    );
  }
}

final class WorkoutSession {
  const WorkoutSession({
    this.id,
    required this.plan,
    required this.scheduledDate,
    required this.status,
    required this.records,
    required this.summary,
    this.startedAt,
    this.finishedAt,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final WorkoutPlan plan;
  final String scheduledDate;
  final WorkoutSessionStatus status;
  final List<ExerciseRecord> records;
  final WorkoutSummary summary;
  final String? startedAt;
  final String? finishedAt;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  WorkoutSession copyWith({
    int? id,
    WorkoutSessionStatus? status,
    List<ExerciseRecord>? records,
    WorkoutSummary? summary,
    String? startedAt,
    String? finishedAt,
    String? notes,
    String? updatedAt,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      plan: plan,
      scheduledDate: scheduledDate,
      status: status ?? this.status,
      records: records ?? this.records,
      summary: summary ?? this.summary,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

final class WorkoutRecommendation {
  const WorkoutRecommendation({
    required this.title,
    required this.message,
    required this.priority,
  });

  final String title;
  final String message;
  final int priority;
}
