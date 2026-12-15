enum HealthConnectMetric {
  steps,
  distanceMeters,
  caloriesKcal,
  heartRateBpm,
  restingHeartRateBpm,
  sleepMinutes,
  spo2Percent,
  hrvMilliseconds,
  workout,
}

enum HealthConnectAvailability {
  available,
  updateRequired,
  unavailable,
  unsupportedPlatform,
}

enum HealthConnectRecordingMethod { automatic, active, unknown, manual }

enum HealthConnectSyncState {
  never,
  success,
  noData,
  disabled,
  unavailable,
  permissionRequired,
  failed,
}

final class HealthConnectRecord {
  const HealthConnectRecord({
    this.id,
    this.providerId = 'health_connect',
    required this.externalId,
    required this.metric,
    required this.value,
    required this.unit,
    required this.startTime,
    required this.endTime,
    required this.localDate,
    required this.sourceId,
    required this.sourceName,
    required this.recordingMethod,
    this.payloadJson,
    required this.importedAt,
    required this.updatedAt,
  });

  final int? id;
  final String providerId;
  final String externalId;
  final HealthConnectMetric metric;
  final double? value;
  final String unit;
  final DateTime startTime;
  final DateTime endTime;
  final String localDate;
  final String sourceId;
  final String sourceName;
  final HealthConnectRecordingMethod recordingMethod;
  final String? payloadJson;
  final DateTime importedAt;
  final DateTime updatedAt;

  factory HealthConnectRecord.fromMap(Map<String, Object?> map) {
    return HealthConnectRecord(
      id: map['id'] as int?,
      providerId: map['provider_id']! as String,
      externalId: map['external_id']! as String,
      metric: HealthConnectMetric.values.byName(map['metric_type']! as String),
      value: (map['numeric_value'] as num?)?.toDouble(),
      unit: map['unit']! as String,
      startTime: DateTime.parse(map['start_time']! as String).toUtc(),
      endTime: DateTime.parse(map['end_time']! as String).toUtc(),
      localDate: map['local_date']! as String,
      sourceId: map['source_id']! as String,
      sourceName: map['source_name']! as String,
      recordingMethod: HealthConnectRecordingMethod.values.byName(
        map['recording_method']! as String,
      ),
      payloadJson: map['payload_json'] as String?,
      importedAt: DateTime.parse(map['imported_at']! as String).toUtc(),
      updatedAt: DateTime.parse(map['updated_at']! as String).toUtc(),
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'provider_id': providerId,
    'external_id': externalId,
    'metric_type': metric.name,
    'numeric_value': value,
    'unit': unit,
    'start_time': startTime.toUtc().toIso8601String(),
    'end_time': endTime.toUtc().toIso8601String(),
    'local_date': localDate,
    'source_id': sourceId,
    'source_name': sourceName,
    'recording_method': recordingMethod.name,
    'payload_json': payloadJson,
    'imported_at': importedAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };
}

final class HealthConnectUpsertResult {
  const HealthConnectUpsertResult({
    required this.insertedCount,
    required this.updatedCount,
  });

  final int insertedCount;
  final int updatedCount;
}

final class HealthConnectSyncRun {
  const HealthConnectSyncRun({
    this.id,
    required this.startedAt,
    required this.completedAt,
    required this.state,
    required this.fetchedCount,
    required this.insertedCount,
    required this.updatedCount,
    required this.sourceCount,
    this.message,
    this.errorMessage,
  });

  final int? id;
  final DateTime startedAt;
  final DateTime completedAt;
  final HealthConnectSyncState state;
  final int fetchedCount;
  final int insertedCount;
  final int updatedCount;
  final int sourceCount;
  final String? message;
  final String? errorMessage;

  factory HealthConnectSyncRun.fromMap(Map<String, Object?> map) {
    return HealthConnectSyncRun(
      id: map['id'] as int?,
      startedAt: DateTime.parse(map['started_at']! as String).toUtc(),
      completedAt: DateTime.parse(map['completed_at']! as String).toUtc(),
      state: HealthConnectSyncState.values.byName(map['status']! as String),
      fetchedCount: map['fetched_count']! as int,
      insertedCount: map['inserted_count']! as int,
      updatedCount: map['updated_count']! as int,
      sourceCount: map['source_count']! as int,
      message: map['message'] as String?,
      errorMessage: map['error_message'] as String?,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'started_at': startedAt.toUtc().toIso8601String(),
    'completed_at': completedAt.toUtc().toIso8601String(),
    'status': state.name,
    'fetched_count': fetchedCount,
    'inserted_count': insertedCount,
    'updated_count': updatedCount,
    'source_count': sourceCount,
    'message': message,
    'error_message': errorMessage,
  };
}

final class HealthConnectStatus {
  const HealthConnectStatus({
    required this.enabled,
    required this.availability,
    required this.permissionGranted,
    required this.lastRun,
    required this.sourceNames,
  });

  final bool enabled;
  final HealthConnectAvailability availability;
  final bool permissionGranted;
  final HealthConnectSyncRun? lastRun;
  final List<String> sourceNames;

  bool get canSync =>
      enabled &&
      availability == HealthConnectAvailability.available &&
      permissionGranted;
}

final class HealthConnectDailySnapshot {
  const HealthConnectDailySnapshot({
    this.steps = 0,
    this.distanceMeters = 0,
    this.caloriesKcal = 0,
    this.sleepMinutes = 0,
    this.heartRateBpm,
    this.restingHeartRateBpm,
    this.spo2Percent,
    this.hrvMilliseconds,
    this.workoutCount = 0,
    this.sourceNames = const <String>[],
  });

  final int steps;
  final double distanceMeters;
  final double caloriesKcal;
  final int sleepMinutes;
  final double? heartRateBpm;
  final double? restingHeartRateBpm;
  final double? spo2Percent;
  final double? hrvMilliseconds;
  final int workoutCount;
  final List<String> sourceNames;
}
