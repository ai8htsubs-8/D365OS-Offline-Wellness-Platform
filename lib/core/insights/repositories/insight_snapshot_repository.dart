import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/insight_models.dart';
import '../validators/insight_snapshot_validator.dart';

final class InsightSnapshotRepository {
  const InsightSnapshotRepository(
    this.db, {
    this.validator = const InsightSnapshotValidator(),
  });

  final Database db;
  final InsightSnapshotValidator validator;

  Future<InsightSnapshot> save(InsightSnapshot snapshot) async {
    validator.validate(snapshot);
    final existing = await getByDate(snapshot.localDate);
    final values = snapshot
        .copyWith(id: existing?.id, updatedAt: utcNowIso())
        .toMap();
    if (existing == null) {
      values.remove('id');
      final id = await db.insert('insight_snapshots', values);
      return (await getById(id))!;
    }
    await db.update(
      'insight_snapshots',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
    return (await getByDate(snapshot.localDate))!;
  }

  Future<InsightSnapshot?> getById(int id) async {
    final rows = await db.query(
      'insight_snapshots',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : InsightSnapshot.fromMap(rows.single);
  }

  Future<InsightSnapshot?> getByDate(String localDate) async {
    final rows = await db.query(
      'insight_snapshots',
      where: 'snapshot_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : InsightSnapshot.fromMap(rows.single);
  }

  Future<List<InsightSnapshot>> getRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await db.query(
      'insight_snapshots',
      where: 'snapshot_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(InsightSnapshot.fromMap).toList(growable: false);
  }

  Future<List<InsightSnapshot>> list() async {
    final rows = await db.query(
      'insight_snapshots',
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(InsightSnapshot.fromMap).toList(growable: false);
  }
}
