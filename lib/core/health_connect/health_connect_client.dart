import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

import 'health_connect_models.dart';

abstract interface class HealthConnectClient {
  Future<HealthConnectAvailability> availability();
  Future<bool> hasPermissions();
  Future<bool> requestPermissions();
  Future<void> installOrUpdate();
  Future<List<HealthConnectRecord>> fetch({
    required DateTime from,
    required DateTime to,
    required DateTime importedAt,
  });
}

final class FlutterHealthConnectClient implements HealthConnectClient {
  FlutterHealthConnectClient({Health? health}) : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  static const List<HealthDataType> _types = <HealthDataType>[
    HealthDataType.STEPS,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.TOTAL_CALORIES_BURNED,
    HealthDataType.HEART_RATE,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.SLEEP_SESSION,
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
    HealthDataType.WORKOUT,
  ];

  @override
  Future<HealthConnectAvailability> availability() async {
    if (!Platform.isAndroid) {
      return HealthConnectAvailability.unsupportedPlatform;
    }
    await _configure();
    final status = await _health.getHealthConnectSdkStatus();
    return switch (status) {
      HealthConnectSdkStatus.sdkAvailable =>
        HealthConnectAvailability.available,
      HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
        HealthConnectAvailability.updateRequired,
      _ => HealthConnectAvailability.unavailable,
    };
  }

  @override
  Future<bool> hasPermissions() async {
    if (await availability() != HealthConnectAvailability.available) {
      return false;
    }
    final activityGranted = await Permission.activityRecognition.isGranted;
    final healthGranted = await _health.hasPermissions(
      _types,
      permissions: List<HealthDataAccess>.filled(
        _types.length,
        HealthDataAccess.READ,
      ),
    );
    return activityGranted && healthGranted == true;
  }

  @override
  Future<bool> requestPermissions() async {
    if (await availability() != HealthConnectAvailability.available) {
      return false;
    }
    final activityStatus = await Permission.activityRecognition.request();
    if (!activityStatus.isGranted) {
      return false;
    }
    final granted = await _health.requestAuthorization(
      _types,
      permissions: List<HealthDataAccess>.filled(
        _types.length,
        HealthDataAccess.READ,
      ),
    );
    return granted && await hasPermissions();
  }

  @override
  Future<void> installOrUpdate() async {
    if (!Platform.isAndroid) {
      return;
    }
    await _configure();
    await _health.installHealthConnect();
  }

  @override
  Future<List<HealthConnectRecord>> fetch({
    required DateTime from,
    required DateTime to,
    required DateTime importedAt,
  }) async {
    await _configure();
    final points = await _health.getHealthDataFromTypes(
      types: _types,
      startTime: from,
      endTime: to,
    );
    return points
        .map((point) => _toRecord(point, importedAt))
        .toList(growable: false);
  }

  Future<void> _configure() async {
    if (_configured) {
      return;
    }
    await _health.configure();
    _configured = true;
  }

  HealthConnectRecord _toRecord(HealthDataPoint point, DateTime importedAt) {
    final metric = _metric(point.type);
    final value = metric == HealthConnectMetric.sleepMinutes
        ? point.dateTo.difference(point.dateFrom).inMinutes.toDouble()
        : switch (point.value) {
            NumericHealthValue(:final numericValue) => numericValue.toDouble(),
            WorkoutHealthValue() =>
              point.dateTo.difference(point.dateFrom).inMinutes.toDouble(),
            _ => null,
          };
    final payload = switch (point.value) {
      WorkoutHealthValue(
        :final workoutActivityType,
        :final totalEnergyBurned,
        :final totalEnergyBurnedUnit,
        :final totalDistance,
        :final totalDistanceUnit,
        :final totalSteps,
        :final totalStepsUnit,
      ) =>
        jsonEncode(<String, Object?>{
          'activity': workoutActivityType.name,
          'energy': totalEnergyBurned,
          'energyUnit': totalEnergyBurnedUnit?.name,
          'distance': totalDistance,
          'distanceUnit': totalDistanceUnit?.name,
          'steps': totalSteps,
          'stepsUnit': totalStepsUnit?.name,
        }),
      _ => null,
    };
    final sourceId = point.sourceId.trim().isEmpty
        ? 'unknown_source'
        : point.sourceId;
    final externalId = point.uuid.trim().isEmpty
        ? sha256
              .convert(
                utf8.encode(
                  '${point.type.name}|$sourceId|${point.dateFrom.toUtc().toIso8601String()}|${point.dateTo.toUtc().toIso8601String()}|$value',
                ),
              )
              .toString()
        : point.uuid;
    return HealthConnectRecord(
      externalId: externalId,
      metric: metric,
      value: value,
      unit: metric == HealthConnectMetric.workout ? 'minutes' : point.unit.name,
      startTime: point.dateFrom.toUtc(),
      endTime: point.dateTo.toUtc(),
      localDate: _localDate(
        metric == HealthConnectMetric.sleepMinutes
            ? point.dateTo.toLocal()
            : point.dateFrom.toLocal(),
      ),
      sourceId: sourceId,
      sourceName: point.sourceName,
      recordingMethod: _recordingMethod(point.recordingMethod),
      payloadJson: payload,
      importedAt: importedAt.toUtc(),
      updatedAt: importedAt.toUtc(),
    );
  }

  HealthConnectMetric _metric(HealthDataType type) => switch (type) {
    HealthDataType.STEPS => HealthConnectMetric.steps,
    HealthDataType.DISTANCE_DELTA => HealthConnectMetric.distanceMeters,
    HealthDataType.TOTAL_CALORIES_BURNED => HealthConnectMetric.caloriesKcal,
    HealthDataType.HEART_RATE => HealthConnectMetric.heartRateBpm,
    HealthDataType.RESTING_HEART_RATE =>
      HealthConnectMetric.restingHeartRateBpm,
    HealthDataType.SLEEP_SESSION => HealthConnectMetric.sleepMinutes,
    HealthDataType.BLOOD_OXYGEN => HealthConnectMetric.spo2Percent,
    HealthDataType.HEART_RATE_VARIABILITY_RMSSD =>
      HealthConnectMetric.hrvMilliseconds,
    HealthDataType.WORKOUT => HealthConnectMetric.workout,
    _ => throw ArgumentError('Unsupported Health Connect type: $type'),
  };

  HealthConnectRecordingMethod _recordingMethod(RecordingMethod method) {
    return switch (method) {
      RecordingMethod.automatic => HealthConnectRecordingMethod.automatic,
      RecordingMethod.active => HealthConnectRecordingMethod.active,
      RecordingMethod.manual => HealthConnectRecordingMethod.manual,
      RecordingMethod.unknown => HealthConnectRecordingMethod.unknown,
    };
  }

  String _localDate(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';
  }
}
