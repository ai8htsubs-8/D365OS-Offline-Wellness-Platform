import 'package:sqflite/sqflite.dart';

import '../../database/models/model_helpers.dart';
import '../models/recovery_models.dart';
import '../validators/recovery_validator.dart';

final class RecoverySnapshotRepository {
  const RecoverySnapshotRepository(
    this.db, {
    this.validator = const RecoveryValidator(),
  });

  final Database db;
  final RecoveryValidator validator;

  Future<RecoverySnapshot> save(RecoverySnapshot snapshot) async {
    validator.snapshot(snapshot);
    final existing = await getByDate(snapshot.localDate);
    final values = snapshot
        .copyWith(id: existing?.id, updatedAt: utcNowIso())
        .toMap();
    if (existing == null) {
      values.remove('id');
      final id = await db.insert('recovery_snapshots', values);
      return (await getById(id))!;
    }
    await db.update(
      'recovery_snapshots',
      values,
      where: 'id = ?',
      whereArgs: <Object?>[existing.id],
    );
    return (await getByDate(snapshot.localDate))!;
  }

  Future<RecoverySnapshot?> getById(int id) async {
    final rows = await db.query(
      'recovery_snapshots',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : RecoverySnapshot.fromMap(rows.single);
  }

  Future<RecoverySnapshot?> getByDate(String localDate) async {
    final rows = await db.query(
      'recovery_snapshots',
      where: 'snapshot_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : RecoverySnapshot.fromMap(rows.single);
  }

  Future<List<RecoverySnapshot>> getRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await db.query(
      'recovery_snapshots',
      where: 'snapshot_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(RecoverySnapshot.fromMap).toList(growable: false);
  }

  Future<List<RecoverySnapshot>> list() async {
    final rows = await db.query(
      'recovery_snapshots',
      orderBy: 'snapshot_date ASC',
    );
    return rows.map(RecoverySnapshot.fromMap).toList(growable: false);
  }
}
