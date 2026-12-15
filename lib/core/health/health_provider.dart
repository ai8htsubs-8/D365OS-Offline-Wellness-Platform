import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import '../health_connect/health_connect_models.dart';
import '../health_connect/health_connect_sync_service.dart';
import 'health_metric.dart';
import 'health_reading.dart';
import 'health_sync_result.dart';

abstract interface class HealthProvider {
  String get providerId;
  Future<Result<bool>> isAvailable();
  Future<Result<List<HealthReading>>> fetchReadings({
    required HealthMetric metric,
    required DateTime from,
    required DateTime to,
  });
  Future<Result<HealthSyncResult>> sync({
    required DateTime from,
    required DateTime to,
  });
}

final class ManualHealthProvider implements HealthProvider {
  ManualHealthProvider({
    Iterable<HealthReading> readings = const <HealthReading>[],
  }) : _readings = List<HealthReading>.unmodifiable(readings);

  final List<HealthReading> _readings;

  @override
  String get providerId => 'manual';

  @override
  Future<Result<bool>> isAvailable() async => const Result<bool>.success(true);

  @override
  Future<Result<List<HealthReading>>> fetchReadings({
    required HealthMetric metric,
    required DateTime from,
    required DateTime to,
  }) async {
    final readings = _readings.where((reading) {
      final inRange =
          !reading.recordedAt.isBefore(from) && reading.recordedAt.isBefore(to);
      return reading.metric == metric && inRange;
    }).toList();
    return Result<List<HealthReading>>.success(
      List<HealthReading>.unmodifiable(readings),
    );
  }

  @override
  Future<Result<HealthSyncResult>> sync({
    required DateTime from,
    required DateTime to,
  }) async {
    final now = DateTime.now().toUtc();
    return Result<HealthSyncResult>.success(
      HealthSyncResult(syncedCount: 0, startedAt: now, completedAt: now),
    );
  }
}

final class HealthConnectProvider implements HealthProvider {
  const HealthConnectProvider(this.service);

  final HealthConnectSyncService service;

  @override
  String get providerId => 'health_connect';

  @override
  Future<Result<bool>> isAvailable() async {
    final status = await service.status();
    return status.when(
      success: (value) => Result<bool>.success(
        value.availability == HealthConnectAvailability.available,
      ),
      failure: Result<bool>.failure,
    );
  }

  @override
  Future<Result<List<HealthReading>>> fetchReadings({
    required HealthMetric metric,
    required DateTime from,
    required DateTime to,
  }) async {
    final mapped = _metric(metric);
    if (mapped == null) {
      return Result<List<HealthReading>>.failure(
        ValidationFailure(
          message: 'Health Connect does not support ${metric.name}.',
        ),
      );
    }
    try {
      final records = await service.recordsInRange(from, to);
      return Result<List<HealthReading>>.success(
        records
            .where(
              (record) =>
                  record.metric == mapped &&
                  !record.endTime.isBefore(from) &&
                  record.startTime.isBefore(to),
            )
            .map(
              (record) => HealthReading(
                id: record.externalId,
                metric: metric,
                value: record.value ?? 0,
                unit: record.unit,
                recordedAt: record.endTime,
                source: record.sourceName,
                metadata: <String, Object?>{
                  'sourceId': record.sourceId,
                  'recordingMethod': record.recordingMethod.name,
                },
              ),
            )
            .toList(growable: false),
      );
    } on Object catch (error) {
      return Result<List<HealthReading>>.failure(
        StorageFailure(
          message: 'Unable to read imported Health Connect records',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<HealthSyncResult>> sync({
    required DateTime from,
    required DateTime to,
  }) async {
    final result = await service.sync();
    return result.when(
      success: (run) => Result<HealthSyncResult>.success(
        HealthSyncResult(
          syncedCount: run.insertedCount + run.updatedCount,
          startedAt: run.startedAt,
          completedAt: run.completedAt,
        ),
      ),
      failure: Result<HealthSyncResult>.failure,
    );
  }

  HealthConnectMetric? _metric(HealthMetric metric) => switch (metric) {
    HealthMetric.steps => HealthConnectMetric.steps,
    HealthMetric.distance => HealthConnectMetric.distanceMeters,
    HealthMetric.heartRate => HealthConnectMetric.heartRateBpm,
    HealthMetric.restingHeartRate => HealthConnectMetric.restingHeartRateBpm,
    HealthMetric.sleepDuration => HealthConnectMetric.sleepMinutes,
    HealthMetric.spo2 => HealthConnectMetric.spo2Percent,
    HealthMetric.hrv => HealthConnectMetric.hrvMilliseconds,
    HealthMetric.workout => HealthConnectMetric.workout,
    HealthMetric.calories => HealthConnectMetric.caloriesKcal,
    HealthMetric.weight || HealthMetric.water || HealthMetric.custom => null,
  };
}

final class WearableProvider implements HealthProvider {
  const WearableProvider();

  @override
  String get providerId => 'wearable';

  @override
  Future<Result<bool>> isAvailable() async => const Result<bool>.success(false);

  @override
  Future<Result<List<HealthReading>>> fetchReadings({
    required HealthMetric metric,
    required DateTime from,
    required DateTime to,
  }) async {
    return const Result<List<HealthReading>>.failure(
      StorageFailure(
        message: 'Wearable provider is not implemented in this milestone',
      ),
    );
  }

  @override
  Future<Result<HealthSyncResult>> sync({
    required DateTime from,
    required DateTime to,
  }) async {
    return const Result<HealthSyncResult>.failure(
      StorageFailure(
        message: 'Wearable sync is not implemented in this milestone',
      ),
    );
  }
}
