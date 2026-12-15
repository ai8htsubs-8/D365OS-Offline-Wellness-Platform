import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/appearance_models.dart';

final class AppearanceRoutineLogRepository {
  const AppearanceRoutineLogRepository(this.db);

  final Database db;

  Future<AppearanceRoutineLog> create(AppearanceRoutineLog log) async {
    final existing = await find(
      localDate: log.localDate,
      category: log.category,
      action: log.action,
    );
    if (existing != null) {
      throw ArgumentError('Duplicate appearance routine entry');
    }
    final values = log.toMap()..remove('id');
    final id = await db.insert('appearance_routine_logs', values);
    return (await getById(id))!;
  }

  Future<AppearanceRoutineLog?> getById(int id) async {
    final rows = await db.query(
      'appearance_routine_logs',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : AppearanceRoutineLog.fromMap(rows.single);
  }

  Future<AppearanceRoutineLog?> find({
    required String localDate,
    required AppearanceCategory category,
    required String action,
  }) async {
    final rows = await db.query(
      'appearance_routine_logs',
      where: 'log_date = ? AND category = ? AND action = ?',
      whereArgs: <Object?>[localDate, category.name, action],
      limit: 1,
    );
    return rows.isEmpty ? null : AppearanceRoutineLog.fromMap(rows.single);
  }

  Future<List<AppearanceRoutineLog>> getByDate(String localDate) async {
    final rows = await db.query(
      'appearance_routine_logs',
      where: 'log_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'category ASC, action ASC',
    );
    return rows.map(AppearanceRoutineLog.fromMap).toList(growable: false);
  }

  Future<List<AppearanceRoutineLog>> getRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await db.query(
      'appearance_routine_logs',
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'log_date ASC, category ASC, action ASC',
    );
    return rows.map(AppearanceRoutineLog.fromMap).toList(growable: false);
  }

  Future<AppearanceRoutineLog?> latestForAction({
    required AppearanceCategory category,
    required String action,
    required String throughDate,
  }) async {
    final rows = await db.query(
      'appearance_routine_logs',
      where: 'category = ? AND action = ? AND log_date <= ? AND completed = 1',
      whereArgs: <Object?>[category.name, action, throughDate],
      orderBy: 'log_date DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : AppearanceRoutineLog.fromMap(rows.single);
  }

  Future<List<AppearanceRoutineLog>> list() async {
    final rows = await db.query(
      'appearance_routine_logs',
      orderBy: 'log_date ASC, id ASC',
    );
    return rows.map(AppearanceRoutineLog.fromMap).toList(growable: false);
  }

  Future<AppearanceRoutineLog> touch(AppearanceRoutineLog log) async {
    final id = log.id;
    if (id == null) {
      throw ArgumentError('Cannot update appearance routine without id');
    }
    await db.update(
      'appearance_routine_logs',
      log.copyWith(updatedAt: utcNowIso()).toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    return (await getById(id))!;
  }
}
