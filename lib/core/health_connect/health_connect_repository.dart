import 'package:sqflite/sqflite.dart';

import 'health_connect_models.dart';

final class HealthConnectRepository {
  const HealthConnectRepository(this.db);

  final Database db;

  Future<HealthConnectUpsertResult> upsertAll(
    Iterable<HealthConnectRecord> records,
  ) {
    return db.transaction((txn) async {
      var inserted = 0;
      var updated = 0;
      for (final record in records) {
        final existing = await txn.query(
          'health_connect_records',
          columns: const <String>['id'],
          where: 'provider_id = ? AND external_id = ? AND metric_type = ?',
          whereArgs: <Object?>[
            record.providerId,
            record.externalId,
            record.metric.name,
          ],
          limit: 1,
        );
        final values = record.toMap()..remove('id');
        if (existing.isEmpty) {
          await txn.insert('health_connect_records', values);
          inserted++;
        } else {
          await txn.update(
            'health_connect_records',
            values,
            where: 'id = ?',
            whereArgs: <Object?>[existing.single['id']],
          );
          updated++;
        }
      }
      return HealthConnectUpsertResult(
        insertedCount: inserted,
        updatedCount: updated,
      );
    });
  }

  Future<List<HealthConnectRecord>> recordsByDate(String localDate) async {
    final rows = await db.query(
      'health_connect_records',
      where: 'local_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'start_time ASC, id ASC',
    );
    return rows.map(HealthConnectRecord.fromMap).toList(growable: false);
  }

  Future<List<HealthConnectRecord>> recordsInRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await db.query(
      'health_connect_records',
      where: 'local_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'local_date ASC, start_time ASC, id ASC',
    );
    return rows.map(HealthConnectRecord.fromMap).toList(growable: false);
  }

  Future<List<String>> sourceNames() async {
    final rows = await db.rawQuery('''SELECT DISTINCT source_name
         FROM health_connect_records
         WHERE source_name <> ''
         ORDER BY source_name ASC''');
    return rows
        .map((row) => row['source_name']! as String)
        .toList(growable: false);
  }

  Future<void> saveSyncRun(HealthConnectSyncRun run) async {
    final values = run.toMap()..remove('id');
    await db.insert('health_connect_sync_runs', values);
  }

  Future<HealthConnectSyncRun?> latestSyncRun() async {
    final rows = await db.query(
      'health_connect_sync_runs',
      orderBy: 'completed_at DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : HealthConnectSyncRun.fromMap(rows.single);
  }
}

final class HealthConnectConflictResolver {
  const HealthConnectConflictResolver();

  HealthConnectDailySnapshot resolve(List<HealthConnectRecord> records) {
    final selectedSources = <String>{};

    final steps = _sumSelected(
      records,
      HealthConnectMetric.steps,
      selectedSources,
    ).round();
    final distance = _sumSelected(
      records,
      HealthConnectMetric.distanceMeters,
      selectedSources,
    );
    final calories = _sumSelected(
      records,
      HealthConnectMetric.caloriesKcal,
      selectedSources,
    );
    final sleep = _sumSelected(
      records,
      HealthConnectMetric.sleepMinutes,
      selectedSources,
    ).round();
    final workoutCount = _selectedGroup(
      records,
      HealthConnectMetric.workout,
    ).length;
    for (final record in _selectedGroup(records, HealthConnectMetric.workout)) {
      selectedSources.add(_sourceLabel(record));
    }

    return HealthConnectDailySnapshot(
      steps: steps,
      distanceMeters: distance,
      caloriesKcal: calories,
      sleepMinutes: sleep,
      heartRateBpm: _latest(
        records,
        HealthConnectMetric.heartRateBpm,
        selectedSources,
      ),
      restingHeartRateBpm: _latest(
        records,
        HealthConnectMetric.restingHeartRateBpm,
        selectedSources,
      ),
      spo2Percent: _latest(
        records,
        HealthConnectMetric.spo2Percent,
        selectedSources,
      ),
      hrvMilliseconds: _latest(
        records,
        HealthConnectMetric.hrvMilliseconds,
        selectedSources,
      ),
      workoutCount: workoutCount,
      sourceNames: selectedSources.toList()..sort(),
    );
  }

  double _sumSelected(
    List<HealthConnectRecord> records,
    HealthConnectMetric metric,
    Set<String> selectedSources,
  ) {
    final selected = _selectedGroup(records, metric);
    for (final record in selected) {
      selectedSources.add(_sourceLabel(record));
    }
    return selected.fold<double>(0, (sum, record) => sum + (record.value ?? 0));
  }

  List<HealthConnectRecord> _selectedGroup(
    List<HealthConnectRecord> records,
    HealthConnectMetric metric,
  ) {
    final matching = records.where((record) => record.metric == metric);
    final groups = <String, List<HealthConnectRecord>>{};
    for (final record in matching) {
      groups
          .putIfAbsent(record.sourceId, () => <HealthConnectRecord>[])
          .add(record);
    }
    if (groups.isEmpty) {
      return const <HealthConnectRecord>[];
    }
    final candidates = groups.entries.toList()
      ..sort((left, right) {
        final rankCompare = _groupRank(
          right.value,
        ).compareTo(_groupRank(left.value));
        if (rankCompare != 0) {
          return rankCompare;
        }
        return left.key.compareTo(right.key);
      });
    return candidates.first.value;
  }

  double? _latest(
    List<HealthConnectRecord> records,
    HealthConnectMetric metric,
    Set<String> selectedSources,
  ) {
    final matching =
        records
            .where((record) => record.metric == metric && record.value != null)
            .toList()
          ..sort((left, right) {
            final timeCompare = right.endTime.compareTo(left.endTime);
            if (timeCompare != 0) {
              return timeCompare;
            }
            final rankCompare = _rank(
              right.recordingMethod,
            ).compareTo(_rank(left.recordingMethod));
            if (rankCompare != 0) {
              return rankCompare;
            }
            return left.sourceId.compareTo(right.sourceId);
          });
    if (matching.isEmpty) {
      return null;
    }
    selectedSources.add(_sourceLabel(matching.first));
    return matching.first.value;
  }

  int _groupRank(List<HealthConnectRecord> records) {
    return records
        .map((record) => _rank(record.recordingMethod))
        .fold<int>(0, (best, current) => current > best ? current : best);
  }

  int _rank(HealthConnectRecordingMethod method) => switch (method) {
    HealthConnectRecordingMethod.automatic => 4,
    HealthConnectRecordingMethod.active => 3,
    HealthConnectRecordingMethod.unknown => 2,
    HealthConnectRecordingMethod.manual => 1,
  };

  String _sourceLabel(HealthConnectRecord record) {
    return record.sourceName.trim().isEmpty
        ? record.sourceId
        : record.sourceName;
  }
}
