import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/transformation_models.dart';
import '../validation/transformation_snapshot_validator.dart';

final class TransformationSnapshotRepository {
  const TransformationSnapshotRepository(
    this.db, {
    this.validator = const TransformationSnapshotValidator(),
  });

  final Database db;
  final TransformationSnapshotValidator validator;

  Future<TransformationSnapshot> save(TransformationSnapshot snapshot) async {
    validator.validate(snapshot);
    final existing = await getByDate(snapshot.date);
    final now = utcNowIso();
    final values = snapshot.copyWith(id: existing?.id, updatedAt: now).toMap();
    if (existing == null) {
      values.remove('id');
      final id = await db.insert('transformation_snapshots', values);
      final row = await db.query(
        'transformation_snapshots',
        where: 'id = ?',
        whereArgs: <Object?>[id],
        limit: 1,
      );
      return TransformationSnapshot.fromMap(row.single);
    }
    await db.update(
      'transformation_snapshots',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
    return (await getByDate(snapshot.date))!;
  }

  Future<TransformationSnapshot?> getByDate(String localDate) async {
    final rows = await db.query(
      'transformation_snapshots',
      where: 'snapshot_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : TransformationSnapshot.fromMap(rows.single);
  }

  Future<List<TransformationSnapshot>> getRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await db.query(
      'transformation_snapshots',
      where: 'snapshot_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(TransformationSnapshot.fromMap).toList(growable: false);
  }

  Future<List<TransformationSnapshot>> list() async {
    final rows = await db.query(
      'transformation_snapshots',
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(TransformationSnapshot.fromMap).toList(growable: false);
  }
}
