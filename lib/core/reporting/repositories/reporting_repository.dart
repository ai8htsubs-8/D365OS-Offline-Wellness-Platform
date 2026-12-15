import 'package:sqflite/sqflite.dart';

import '../models/reporting_models.dart';

abstract interface class ReportingStore {
  Future<LocalReport> save(LocalReport report);
  Future<List<LocalReport>> listRecent({int limit});
}

final class ReportingRepository implements ReportingStore {
  const ReportingRepository(this.db, {this.retentionPerPeriod = 24});

  final Database db;
  final int retentionPerPeriod;

  @override
  Future<LocalReport> save(LocalReport report) async {
    final existing = await db.query(
      'reports',
      columns: <String>['id', 'created_at'],
      where: 'report_type = ? AND period_start = ? AND period_end = ?',
      whereArgs: <Object?>[
        report.period.name,
        report.periodStart,
        report.periodEnd,
      ],
      limit: 1,
    );
    final values = report.toDatabaseMap()..remove('id');
    int id;
    if (existing.isEmpty) {
      id = await db.insert('reports', values);
    } else {
      id = existing.single['id']! as int;
      values['created_at'] = existing.single['created_at'];
      await db.update(
        'reports',
        values,
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    }
    await _prune(report.period);
    return (await _getById(id))!;
  }

  @override
  Future<List<LocalReport>> listRecent({int limit = 12}) async {
    final safeLimit = limit.clamp(1, 48);
    final rows = await db.query(
      'reports',
      orderBy: 'period_end DESC, updated_at DESC',
      limit: safeLimit,
    );
    return rows.map(LocalReport.fromDatabaseMap).toList(growable: false);
  }

  Future<LocalReport?> _getById(int id) async {
    final rows = await db.query(
      'reports',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return rows.isEmpty ? null : LocalReport.fromDatabaseMap(rows.single);
  }

  Future<void> _prune(ReportingPeriod period) async {
    final rows = await db.query(
      'reports',
      columns: <String>['id'],
      where: 'report_type = ?',
      whereArgs: <Object?>[period.name],
      orderBy: 'period_end DESC, updated_at DESC',
      offset: retentionPerPeriod,
    );
    if (rows.isEmpty) {
      return;
    }
    final ids = rows.map((row) => row['id']! as int).toList(growable: false);
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await db.delete(
      'reports',
      where: 'id IN ($placeholders)',
      whereArgs: ids.cast<Object?>(),
    );
  }
}
