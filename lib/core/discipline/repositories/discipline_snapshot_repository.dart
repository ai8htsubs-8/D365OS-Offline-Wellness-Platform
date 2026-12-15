import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/discipline_snapshot.dart';
import '../validation/discipline_snapshot_validator.dart';

final class DisciplineSnapshotRepository {
  const DisciplineSnapshotRepository(
    this.db, {
    this.validator = const DisciplineSnapshotValidator(),
  });

  final Database db;
  final DisciplineSnapshotValidator validator;

  Future<DisciplineSnapshot> save(DisciplineSnapshot snapshot) async {
    validator.validate(snapshot);
    final existing = await getByDate(snapshot.date);
    final now = utcNowIso();
    final values = snapshot.copyWith(id: existing?.id, updatedAt: now).toMap();
    if (existing == null) {
      values.remove('id');
      final id = await db.insert('discipline_snapshots', values);
      final row = await db.query(
        'discipline_snapshots',
        where: 'id = ?',
        whereArgs: <Object?>[id],
        limit: 1,
      );
      return DisciplineSnapshot.fromMap(row.single);
    }
    await db.update(
      'discipline_snapshots',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
    return (await getByDate(snapshot.date))!;
  }

  Future<DisciplineSnapshot?> getByDate(String localDate) async {
    final rows = await db.query(
      'discipline_snapshots',
      where: 'snapshot_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : DisciplineSnapshot.fromMap(rows.single);
  }

  Future<List<DisciplineSnapshot>> getRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await db.query(
      'discipline_snapshots',
      where: 'snapshot_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(DisciplineSnapshot.fromMap).toList(growable: false);
  }

  Future<List<DisciplineSnapshot>> list() async {
    final rows = await db.query(
      'discipline_snapshots',
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(DisciplineSnapshot.fromMap).toList(growable: false);
  }
}
