import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/appearance_models.dart';

final class AppearanceSnapshotRepository {
  const AppearanceSnapshotRepository(this.db);

  final Database db;

  Future<AppearanceSnapshot> save(AppearanceSnapshot snapshot) async {
    final existing = await getByDate(snapshot.localDate);
    final values = snapshot
        .copyWith(id: existing?.id, updatedAt: utcNowIso())
        .toMap();
    if (existing == null) {
      values.remove('id');
      final id = await db.insert('appearance_snapshots', values);
      return (await getById(id))!;
    }
    await db.update(
      'appearance_snapshots',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
    return (await getByDate(snapshot.localDate))!;
  }

  Future<AppearanceSnapshot?> getById(int id) async {
    final rows = await db.query(
      'appearance_snapshots',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : AppearanceSnapshot.fromMap(rows.single);
  }

  Future<AppearanceSnapshot?> getByDate(String localDate) async {
    final rows = await db.query(
      'appearance_snapshots',
      where: 'snapshot_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : AppearanceSnapshot.fromMap(rows.single);
  }

  Future<List<AppearanceSnapshot>> getRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await db.query(
      'appearance_snapshots',
      where: 'snapshot_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(AppearanceSnapshot.fromMap).toList(growable: false);
  }
}
