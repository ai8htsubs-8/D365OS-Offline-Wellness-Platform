import 'package:sqflite/sqflite.dart';

import '../models/model_helpers.dart';

abstract class DateReadableRepository<T> {
  Future<T> create(T model);
  Future<T?> getById(int id, {bool includeDeleted});
  Future<List<T>> getByDate(String localDate);
  Future<List<T>> getRange(String startDate, String endDate);
  Future<List<T>> list({bool includeDeleted});
}

abstract class SqliteRepositoryBase<T> {
  const SqliteRepositoryBase(
    this.db, {
    required this.tableName,
    required this.fromMap,
  });

  final Database db;
  final String tableName;
  final T Function(Map<String, Object?> map) fromMap;

  Future<T> insert(Map<String, Object?> values) async {
    final cleaned = _withoutNullId(values);
    final id = await db.insert(
      tableName,
      cleaned,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final row = await getMapById(id, includeDeleted: true);
    return fromMap(row!);
  }

  Future<T> updateById(int id, Map<String, Object?> values) async {
    await db.update(
      tableName,
      values,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    final row = await getMapById(id, includeDeleted: true);
    return fromMap(row!);
  }

  Future<T?> getById(int id, {bool includeDeleted = false}) async {
    final row = await getMapById(id, includeDeleted: includeDeleted);
    return row == null ? null : fromMap(row);
  }

  Future<List<T>> queryAll({
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    final rows = await db.query(
      tableName,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy ?? 'id ASC',
    );
    return rows.map(fromMap).toList(growable: false);
  }

  Future<void> softDelete(int id) async {
    await db.update(
      tableName,
      <String, Object?>{'deleted_at': utcNowIso()},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> delete(int id) async {
    await db.delete(tableName, where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<Map<String, Object?>?> getMapById(
    int id, {
    bool includeDeleted = false,
  }) async {
    final hasDeleted = await _hasColumn('deleted_at');
    final where = hasDeleted && !includeDeleted
        ? 'id = ? AND deleted_at IS NULL'
        : 'id = ?';
    final rows = await db.query(
      tableName,
      where: where,
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single;
  }

  Future<bool> _hasColumn(String columnName) async {
    final rows = await db.rawQuery('PRAGMA table_info($tableName)');
    return rows.any((row) => row['name'] == columnName);
  }

  Map<String, Object?> _withoutNullId(Map<String, Object?> values) {
    final copy = Map<String, Object?>.from(values);
    if (copy['id'] == null) {
      copy.remove('id');
    }
    return copy;
  }
}
