import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/health_connect/health_connect.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late AppSettingsRepository settings;
  late HealthConnectRepository repository;
  late FakeHealthConnectClient client;
  late HealthConnectSyncService service;

  final now = DateTime.utc(2026, 7, 18, 12);

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    final db = database.requireOpenDatabase();
    settings = AppSettingsRepository(db);
    repository = HealthConnectRepository(db);
    client = FakeHealthConnectClient();
    service = HealthConnectSyncService(
      client: client,
      repository: repository,
      settings: settings,
      clock: () => now,
    );
  });

  tearDown(() => database.close());

  test('migration v9 creates import storage and disabled opt-in', () async {
    final db = database.requireOpenDatabase();
    final tables = await db.rawQuery(
      '''SELECT name FROM sqlite_master WHERE type = 'table' ''',
    );
    final names = tables.map((row) => row['name']).toSet();

    expect(names, contains('health_connect_records'));
    expect(names, contains('health_connect_sync_runs'));
    expect(
      await settings.getValue(HealthConnectSyncService.enabledKey),
      'false',
    );
  });

  test(
    'explicit opt-in requests permission and imports every scoped metric',
    () async {
      client.records = _allMetrics(now);
      client.permissionGranted = false;

      final result = await service.setEnabled(true);
      final status = result.valueOrNull!;
      final stored = await repository.recordsByDate('2026-07-18');

      expect(client.permissionRequests, 1);
      expect(client.fetchCalls, 1);
      expect(status.enabled, isTrue);
      expect(status.permissionGranted, isTrue);
      expect(
        stored.map((record) => record.metric).toSet(),
        HealthConnectMetric.values.toSet(),
      );
      expect(status.lastRun!.state, HealthConnectSyncState.success);
    },
  );

  test('stable external IDs deduplicate repeated imports', () async {
    client.records = _allMetrics(now);
    await service.setEnabled(true);

    final second = await service.sync();
    final stored = await repository.recordsByDate('2026-07-18');

    expect(second.valueOrNull!.insertedCount, 0);
    expect(second.valueOrNull!.updatedCount, HealthConnectMetric.values.length);
    expect(stored, hasLength(HealthConnectMetric.values.length));
  });

  test('permission denial keeps synchronization disabled', () async {
    client.permissionGranted = false;
    client.requestResult = false;

    final result = await service.setEnabled(true);

    expect(result.valueOrNull!.enabled, isFalse);
    expect(client.permissionRequests, 1);
    expect(client.fetchCalls, 0);
    expect(
      result.valueOrNull!.lastRun!.state,
      HealthConnectSyncState.permissionRequired,
    );
  });

  test('no companion records is a successful graceful fallback', () async {
    await settings.setValue(
      HealthConnectSyncService.enabledKey,
      'true',
      valueType: 'bool',
    );

    final result = await service.sync();

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull!.state, HealthConnectSyncState.noData);
    expect(result.valueOrNull!.message, contains('companion app'));
  });

  test('source rules prefer automatic records and remain deterministic', () {
    final resolver = const HealthConnectConflictResolver();
    final records = <HealthConnectRecord>[
      _record(
        id: 'manual-external',
        metric: HealthConnectMetric.steps,
        value: 15000,
        now: now,
        sourceId: 'companion.manual',
        method: HealthConnectRecordingMethod.manual,
      ),
      _record(
        id: 'automatic',
        metric: HealthConnectMetric.steps,
        value: 6000,
        now: now,
        sourceId: 'watch.automatic',
        method: HealthConnectRecordingMethod.automatic,
      ),
    ];

    final snapshot = resolver.resolve(records);

    expect(snapshot.steps, 6000);
    expect(snapshot.sourceNames, <String>['watch.automatic']);
  });

  test(
    'manual D365OS values override imported movement sleep and vitals',
    () async {
      client.records = _allMetrics(now);
      await service.setEnabled(true);
      final db = database.requireOpenDatabase();
      final health = HealthEngineService(
        settingsRepository: settings,
        waterRepository: WaterLogRepository(db),
        sleepRepository: SleepLogRepository(db),
        stepRepository: StepLogRepository(db),
        smokingRepository: SmokingLogRepository(db),
        measurementRepository: BodyMeasurementRepository(db),
        healthReadingRepository: HealthReadingRepository(db),
        taskRepository: RitualTaskRepository(db),
        healthConnectSyncService: service,
      );

      final imported = await health.loadSummary(localDate: '2026-07-18');
      expect(imported.steps, 6400);
      expect(imported.sleepMinutes, 420);
      expect(imported.latestHeartRate, 72);
      expect(imported.movementFromHealthConnect, isTrue);

      await health.saveManualStepEntry(
        localDate: '2026-07-18',
        steps: 3000,
        distanceKm: 2,
        caloriesBurned: 100,
      );
      await health.saveManualSleepEntry(
        localDate: '2026-07-18',
        durationMinutes: 480,
        quality: SleepQuality.good,
      );
      await health.saveHealthReading(
        localDate: '2026-07-18',
        metricType: HealthMetricType.heartRate,
        value: 66,
        unit: 'bpm',
      );

      final resolved = await health.loadSummary(localDate: '2026-07-18');
      expect(resolved.steps, 3000);
      expect(resolved.distanceKm, 2);
      expect(resolved.caloriesBurned, 100);
      expect(resolved.sleepMinutes, 480);
      expect(resolved.latestHeartRate, 66);
      expect(resolved.movementFromHealthConnect, isFalse);
      expect(resolved.sleepFromHealthConnect, isFalse);
    },
  );

  test(
    'persisted imports remain readable while provider is unavailable',
    () async {
      client.records = _allMetrics(now);
      await service.setEnabled(true);
      client.availabilityValue = HealthConnectAvailability.unavailable;

      final sync = await service.sync();
      final snapshot = await service.dailySnapshot('2026-07-18');

      expect(sync.valueOrNull!.state, HealthConnectSyncState.unavailable);
      expect(snapshot.steps, 6400);
      expect(snapshot.workoutCount, 1);
    },
  );
}

final class FakeHealthConnectClient implements HealthConnectClient {
  HealthConnectAvailability availabilityValue =
      HealthConnectAvailability.available;
  bool permissionGranted = true;
  bool requestResult = true;
  int permissionRequests = 0;
  int fetchCalls = 0;
  List<HealthConnectRecord> records = <HealthConnectRecord>[];

  @override
  Future<HealthConnectAvailability> availability() async => availabilityValue;

  @override
  Future<List<HealthConnectRecord>> fetch({
    required DateTime from,
    required DateTime to,
    required DateTime importedAt,
  }) async {
    fetchCalls++;
    return records;
  }

  @override
  Future<bool> hasPermissions() async => permissionGranted;

  @override
  Future<void> installOrUpdate() async {}

  @override
  Future<bool> requestPermissions() async {
    permissionRequests++;
    permissionGranted = requestResult;
    return requestResult;
  }
}

List<HealthConnectRecord> _allMetrics(DateTime now) {
  const values = <HealthConnectMetric, double>{
    HealthConnectMetric.steps: 6400,
    HealthConnectMetric.distanceMeters: 5100,
    HealthConnectMetric.caloriesKcal: 420,
    HealthConnectMetric.heartRateBpm: 72,
    HealthConnectMetric.restingHeartRateBpm: 58,
    HealthConnectMetric.sleepMinutes: 420,
    HealthConnectMetric.spo2Percent: 98,
    HealthConnectMetric.hrvMilliseconds: 44,
    HealthConnectMetric.workout: 45,
  };
  return values.entries
      .map(
        (entry) => _record(
          id: entry.key.name,
          metric: entry.key,
          value: entry.value,
          now: now,
          sourceId: 'companion.health.connect',
          method: HealthConnectRecordingMethod.automatic,
        ),
      )
      .toList(growable: false);
}

HealthConnectRecord _record({
  required String id,
  required HealthConnectMetric metric,
  required double value,
  required DateTime now,
  required String sourceId,
  required HealthConnectRecordingMethod method,
}) {
  return HealthConnectRecord(
    externalId: id,
    metric: metric,
    value: value,
    unit: metric == HealthConnectMetric.distanceMeters ? 'METER' : 'COUNT',
    startTime: now.subtract(const Duration(hours: 1)),
    endTime: now,
    localDate: '2026-07-18',
    sourceId: sourceId,
    sourceName: sourceId,
    recordingMethod: method,
    importedAt: now,
    updatedAt: now,
  );
}
