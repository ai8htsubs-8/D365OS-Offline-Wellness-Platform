import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/exercise_models.dart';
import '../templates/exercise_library.dart';
import '../templates/workout_plan_templates.dart';

final class WorkoutSessionRepository {
  const WorkoutSessionRepository(this.db);

  final Database db;

  Future<WorkoutPlan> savePlan(WorkoutPlan plan) async {
    final values = _withoutNullId(plan.toPlanMap());
    final id = await db.insert(
      'workout_plans',
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return plan.copyWith(id: id);
  }

  Future<WorkoutPlan?> getPlan(String identifier) async {
    final rows = await db.query(
      'workout_plans',
      where: 'identifier = ?',
      whereArgs: <Object?>[identifier],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final id = rows.single['id'] as int?;
    return WorkoutPlanTemplates.byIdentifier(identifier).copyWith(id: id);
  }

  Future<WorkoutSession> createSession(WorkoutSession session) async {
    final id = await db.insert(
      'workout_sessions',
      _withoutNullId(_sessionMap(session)),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _replaceRecords(
      sessionId: id,
      records: session.records
          .map((record) => record.copyWith(sessionId: id))
          .toList(growable: false),
    );
    final created = await getSession(id);
    if (created == null) {
      throw StateError('Workout session was not persisted');
    }
    return created;
  }

  Future<WorkoutSession> updateSession(WorkoutSession session) async {
    final id = session.id;
    if (id == null) {
      throw ArgumentError('Cannot update workout session without an id');
    }
    await db.update(
      'workout_sessions',
      _sessionMap(session),
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    await _replaceRecords(sessionId: id, records: session.records);
    final updated = await getSession(id);
    if (updated == null) {
      throw StateError('Workout session was not found after update');
    }
    return updated;
  }

  Future<WorkoutSession?> getSession(int id) async {
    final rows = await db.query(
      'workout_sessions',
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return _sessionFromMap(rows.single);
  }

  Future<List<WorkoutSession>> getSessionsByDate(String localDate) async {
    final rows = await db.query(
      'workout_sessions',
      where: 'session_date = ? AND deleted_at IS NULL',
      whereArgs: <Object?>[localDate],
      orderBy: 'id ASC',
    );
    final sessions = <WorkoutSession>[];
    for (final row in rows) {
      sessions.add(await _sessionFromMap(row));
    }
    return List<WorkoutSession>.unmodifiable(sessions);
  }

  Future<void> _replaceRecords({
    required int sessionId,
    required List<ExerciseRecord> records,
  }) async {
    await db.delete(
      'workout_exercises',
      where: 'workout_session_id = ?',
      whereArgs: <Object?>[sessionId],
    );
    for (final record in records) {
      await db.insert(
        'workout_exercises',
        _withoutNullId(record.copyWith(sessionId: sessionId).toMap()),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Map<String, Object?> _sessionMap(WorkoutSession session) {
    final now = utcNowIso();
    return <String, Object?>{
      'id': session.id,
      'session_date': session.scheduledDate,
      'workout_type': session.plan.goal,
      'duration_minutes': session.summary.durationMinutes,
      'intensity': _intensity(session.plan),
      'calories_burned': session.summary.estimatedCalories,
      'status': session.status.name,
      'notes': session.notes,
      'created_at': session.createdAt ?? now,
      'updated_at': session.updatedAt ?? now,
      'deleted_at': null,
      'plan_identifier': session.plan.identifier,
      'title': session.plan.title,
      'started_at': session.startedAt,
      'finished_at': session.finishedAt,
      'estimated_duration_minutes': session.plan.estimatedDurationMinutes,
      'actual_duration_minutes': session.summary.durationMinutes,
      'recovery_status': session.plan.recoveryStatus.name,
      'summary_json': jsonEncode(session.summary.toJson()),
    };
  }

  Future<WorkoutSession> _sessionFromMap(Map<String, Object?> row) async {
    final sessionId = row['id']! as int;
    final planIdentifier = row['plan_identifier'] as String?;
    final plan = planIdentifier == null
        ? WorkoutPlanTemplates.beginner
        : await getPlan(planIdentifier) ??
              WorkoutPlanTemplates.byIdentifier(planIdentifier);
    final records = await _recordsForSession(sessionId);
    final summaryJson = row['summary_json'] as String?;
    final summary = summaryJson == null
        ? WorkoutSummary(
            durationMinutes: (row['duration_minutes']! as num).toInt(),
            estimatedCalories: ((row['calories_burned'] as num?) ?? 0)
                .toDouble(),
            estimatedSteps: 0,
            estimatedDistanceKm: 0,
            totalExercises: records.length,
            completedExercises: records
                .where((record) => record.completed)
                .length,
          )
        : WorkoutSummary.fromJson(
            (jsonDecode(summaryJson) as Map<String, Object?>),
          );
    return WorkoutSession(
      id: sessionId,
      plan: plan,
      scheduledDate: row['session_date']! as String,
      status: _enumFromName(
        WorkoutSessionStatus.values,
        row['status']! as String,
        WorkoutSessionStatus.planned,
      ),
      records: records,
      summary: summary,
      startedAt: row['started_at'] as String?,
      finishedAt: row['finished_at'] as String?,
      notes: row['notes'] as String?,
      createdAt: row['created_at'] as String?,
      updatedAt: row['updated_at'] as String?,
    );
  }

  Future<List<ExerciseRecord>> _recordsForSession(int sessionId) async {
    final rows = await db.query(
      'workout_exercises',
      where: 'workout_session_id = ?',
      whereArgs: <Object?>[sessionId],
      orderBy: 'set_index ASC, id ASC',
    );
    return rows.map(_recordFromMap).toList(growable: false);
  }

  ExerciseRecord _recordFromMap(Map<String, Object?> row) {
    final identifier = row['exercise_identifier'] as String?;
    final name = row['exercise_name']! as String;
    final exercise = _exercise(identifier: identifier, name: name);
    return ExerciseRecord(
      id: row['id'] as int?,
      sessionId: row['workout_session_id'] as int?,
      exercise: exercise,
      groupTitle: row['group_title'] as String? ?? 'Workout',
      setIndex: ((row['set_index'] as num?) ?? 0).toInt(),
      plannedSets: (row['sets']! as num).toInt(),
      plannedReps: ((row['reps'] as num?) ?? 0).toInt(),
      weightKg: (row['weight_kg'] as num?)?.toDouble(),
      durationSeconds: (row['duration_seconds'] as num?)?.toInt(),
      distanceKm: (row['distance_km'] as num?)?.toDouble(),
      completed: ((row['completed'] as num?) ?? 0).toInt() == 1,
      notes: row['notes'] as String?,
      createdAt: row['created_at'] as String?,
      updatedAt: row['updated_at'] as String?,
    );
  }

  ExerciseDefinition _exercise({String? identifier, required String name}) {
    try {
      if (identifier != null) {
        return ExerciseLibrary.byIdentifier(identifier);
      }
      return ExerciseLibrary.byName(name);
    } on ArgumentError {
      return ExerciseDefinition(
        identifier: identifier ?? name.toLowerCase().replaceAll(' ', '_'),
        name: name,
        primaryBodyPart: BodyPart.mobility,
        modality: ExerciseModality.mobility,
        met: 2.5,
      );
    }
  }

  String _intensity(WorkoutPlan plan) {
    if (plan.difficultyLevel <= 1) {
      return 'low';
    }
    if (plan.difficultyLevel == 2) {
      return 'moderate';
    }
    return 'high';
  }

  Map<String, Object?> _withoutNullId(Map<String, Object?> values) {
    final copy = Map<String, Object?>.from(values);
    if (copy['id'] == null) {
      copy.remove('id');
    }
    return copy;
  }
}

T _enumFromName<T extends Enum>(Iterable<T> values, String value, T fallback) {
  return values.firstWhere(
    (item) => item.name == value,
    orElse: () => fallback,
  );
}
