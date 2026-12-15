import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/planning_models.dart';

final class MissionInstanceRepository {
  const MissionInstanceRepository(this.db);

  final Database db;

  Future<MissionInstance> save(MissionInstance mission) async {
    final existing = await getByDate(mission.localDate);
    if (existing != null) {
      return existing;
    }
    final values = Map<String, Object?>.from(mission.toMap())..remove('id');
    final id = await db.insert('mission_instances', values);
    return (await getById(id))!;
  }

  Future<MissionInstance?> getByDate(String localDate) async {
    final rows = await db.query(
      'mission_instances',
      where: 'mission_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : MissionInstance.fromMap(rows.single);
  }

  Future<MissionInstance?> getById(int id) async {
    final rows = await db.query(
      'mission_instances',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : MissionInstance.fromMap(rows.single);
  }
}

final class RoutineInstanceRepository {
  const RoutineInstanceRepository(this.db);

  final Database db;

  Future<List<RoutineInstance>> saveAll(List<RoutineInstance> routines) async {
    final saved = <RoutineInstance>[];
    for (final routine in routines) {
      saved.add(await save(routine));
    }
    return List<RoutineInstance>.unmodifiable(saved);
  }

  Future<RoutineInstance> save(RoutineInstance routine) async {
    final existing = await getByDateAndIdentifier(
      routine.localDate,
      routine.identifier,
    );
    if (existing != null) {
      return existing;
    }
    final values = Map<String, Object?>.from(routine.toMap())..remove('id');
    final id = await db.insert('routine_instances', values);
    return (await getById(id))!;
  }

  Future<List<RoutineInstance>> getByDate(String localDate) async {
    final rows = await db.query(
      'routine_instances',
      where: 'routine_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'id ASC',
    );
    return rows.map(RoutineInstance.fromMap).toList(growable: false);
  }

  Future<RoutineInstance?> getByDateAndIdentifier(
    String localDate,
    String identifier,
  ) async {
    final rows = await db.query(
      'routine_instances',
      where: 'routine_date = ? AND routine_identifier = ?',
      whereArgs: <Object?>[localDate, identifier],
      limit: 1,
    );
    return rows.isEmpty ? null : RoutineInstance.fromMap(rows.single);
  }

  Future<RoutineInstance?> getById(int id) async {
    final rows = await db.query(
      'routine_instances',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : RoutineInstance.fromMap(rows.single);
  }
}

final class ExecutionPlanRepository {
  const ExecutionPlanRepository(this.db);

  final Database db;

  Future<ExecutionPlanRecord> save(ExecutionPlanRecord record) async {
    final existing = await getByDate(record.planDate);
    if (existing != null) {
      return existing;
    }
    final values = Map<String, Object?>.from(record.toMap())..remove('id');
    final id = await db.insert('execution_plans', values);
    return (await getById(id))!;
  }

  Future<ExecutionPlanRecord?> getByDate(String localDate) async {
    final rows = await db.query(
      'execution_plans',
      where: 'plan_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : ExecutionPlanRecord.fromMap(rows.single);
  }

  Future<ExecutionPlanRecord?> getById(int id) async {
    final rows = await db.query(
      'execution_plans',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : ExecutionPlanRecord.fromMap(rows.single);
  }
}

String planningUpdatedAt() => utcNowIso();
