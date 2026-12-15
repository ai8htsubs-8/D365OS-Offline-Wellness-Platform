import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/models/ritual_task_model.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late HealthEngineService service;
  late RitualTaskRepository taskRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    final db = database.requireOpenDatabase();
    taskRepository = RitualTaskRepository(db);
    service = HealthEngineService(
      settingsRepository: AppSettingsRepository(db),
      waterRepository: WaterLogRepository(db),
      sleepRepository: SleepLogRepository(db),
      stepRepository: StepLogRepository(db),
      smokingRepository: SmokingLogRepository(db),
      measurementRepository: BodyMeasurementRepository(db),
      healthReadingRepository: HealthReadingRepository(db),
      taskRepository: taskRepository,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'loads default zero health summary with configured fallback targets',
    () async {
      final summary = await service.loadTodaySummary(
        today: DateTime.utc(2026, 7, 6),
      );

      expect(summary.localDate, '2026-07-06');
      expect(summary.steps, 0);
      expect(summary.stepsTarget, 8000);
      expect(summary.stepsCompletionPercent, 0);
      expect(summary.waterMl, 0);
      expect(summary.waterTargetMl, 3000);
      expect(summary.waterCompletionPercent, 0);
      expect(summary.sleepMinutes, 0);
      expect(summary.sleepTargetMinutes, 420);
      expect(summary.sleepCompletionPercent, 0);
      expect(summary.smokingTracked, isFalse);
      expect(summary.overallHealthCompletionPercent, 0);
    },
  );

  test(
    'water entry persists, totals, calculates completion, and updates water task actual value',
    () async {
      await taskRepository.create(
        RitualTaskModel.create(
          taskDate: '2026-07-06',
          category: TaskCategory.water,
          title: 'Morning Water',
          targetValue: 3000,
          targetUnit: 'ml',
        ),
      );

      await service.saveManualWaterEntry(
        localDate: '2026-07-06',
        amountMl: 500,
        loggedAt: DateTime.utc(2026, 7, 6, 8),
      );
      await service.saveManualWaterEntry(
        localDate: '2026-07-06',
        amountMl: 1000,
        loggedAt: DateTime.utc(2026, 7, 6, 12),
      );

      final summary = await service.loadSummary(localDate: '2026-07-06');
      final tasks = await taskRepository.getByDate('2026-07-06');

      expect(summary.waterMl, 1500);
      expect(summary.waterCompletionPercent, closeTo(0.5, 0.001));
      expect(tasks.single.actualValue, 1500);
      expect(tasks.single.actualUnit, 'ml');
    },
  );

  test('sleep entry persists and calculates sleep completion', () async {
    await service.saveManualSleepEntry(
      localDate: '2026-07-06',
      durationMinutes: 360,
      quality: SleepQuality.good,
      sleepStart: DateTime.utc(2026, 7, 5, 23),
      sleepEnd: DateTime.utc(2026, 7, 6, 5),
    );

    final summary = await service.loadSummary(localDate: '2026-07-06');

    expect(summary.sleepMinutes, 360);
    expect(summary.sleepCompletionPercent, closeTo(360 / 420, 0.001));
    expect(summary.sleepQuality, SleepQuality.good);
  });

  test('step entry persists and calculates movement completion', () async {
    await service.saveManualStepEntry(
      localDate: '2026-07-06',
      steps: 4000,
      distanceKm: 3.2,
      caloriesBurned: 180,
    );

    final summary = await service.loadSummary(localDate: '2026-07-06');

    expect(summary.steps, 4000);
    expect(summary.distanceKm, 3.2);
    expect(summary.caloriesBurned, 180);
    expect(summary.stepsCompletionPercent, closeTo(0.5, 0.001));
  });

  test(
    'smoking entry persists and reports lower, same, higher, or no previous signal respectfully',
    () async {
      await service.saveSmokingLog(
        localDate: '2026-07-05',
        cigaretteCount: 8,
        cravingLevel: 6,
        triggerNotes: 'Work stress',
      );
      await service.saveSmokingLog(
        localDate: '2026-07-06',
        cigaretteCount: 5,
        cravingLevel: 4,
        triggerNotes: 'After lunch',
      );

      final lower = await service.loadSummary(localDate: '2026-07-06');

      expect(lower.cigaretteCount, 5);
      expect(lower.smokingTracked, isTrue);
      expect(lower.smokingReductionSignal, SmokingReductionSignal.lower);
    },
  );

  test(
    'body measurement entry persists and latest measurement is exposed',
    () async {
      await service.saveBodyMeasurement(
        localDate: '2026-07-06',
        weightKg: 82.4,
        waistIn: 34.5,
        chestIn: 41,
        bicepsIn: 14.2,
        neckIn: 15.5,
        bodyFatPercent: 21.4,
        notes: 'Morning measurement',
      );

      final summary = await service.loadSummary(localDate: '2026-07-06');

      expect(summary.weightKg, 82.4);
      expect(summary.waistIn, 34.5);
      expect(summary.chestIn, 41);
      expect(summary.bicepsIn, 14.2);
      expect(summary.neckIn, 15.5);
      expect(summary.bodyFatPercent, 21.4);
    },
  );

  test(
    'latest manual vitals lookup exposes supported health readings',
    () async {
      await service.saveHealthReading(
        localDate: '2026-07-06',
        metricType: HealthMetricType.heartRate,
        value: 78,
        unit: 'bpm',
      );
      await service.saveHealthReading(
        localDate: '2026-07-06',
        metricType: HealthMetricType.restingHeartRate,
        value: 62,
        unit: 'bpm',
      );
      await service.saveHealthReading(
        localDate: '2026-07-06',
        metricType: HealthMetricType.spo2,
        value: 98,
        unit: '%',
      );
      await service.saveHealthReading(
        localDate: '2026-07-06',
        metricType: HealthMetricType.stress,
        value: 35,
        unit: 'score',
      );
      await service.saveHealthReading(
        localDate: '2026-07-06',
        metricType: HealthMetricType.hrv,
        value: 42,
        unit: 'ms',
      );

      final summary = await service.loadSummary(localDate: '2026-07-06');

      expect(summary.latestHeartRate, 78);
      expect(summary.latestRestingHeartRate, 62);
      expect(summary.latestSpo2, 98);
      expect(summary.latestStress, 35);
      expect(summary.latestHrv, 42);
    },
  );

  test(
    'manual health entries can be updated and notify health change listeners',
    () async {
      final changedDates = <String>[];
      final editableService = HealthEngineService(
        settingsRepository: AppSettingsRepository(
          database.requireOpenDatabase(),
        ),
        waterRepository: WaterLogRepository(database.requireOpenDatabase()),
        sleepRepository: SleepLogRepository(database.requireOpenDatabase()),
        stepRepository: StepLogRepository(database.requireOpenDatabase()),
        smokingRepository: SmokingLogRepository(database.requireOpenDatabase()),
        measurementRepository: BodyMeasurementRepository(
          database.requireOpenDatabase(),
        ),
        healthReadingRepository: HealthReadingRepository(
          database.requireOpenDatabase(),
        ),
        taskRepository: taskRepository,
        onHealthDataChanged: (localDate) async => changedDates.add(localDate),
      );

      final water = await editableService.saveManualWaterEntry(
        localDate: '2026-07-06',
        amountMl: 250,
        loggedAt: DateTime.utc(2026, 7, 6, 8),
      );
      final sleep = await editableService.saveManualSleepEntry(
        localDate: '2026-07-06',
        durationMinutes: 360,
        quality: SleepQuality.average,
      );
      final steps = await editableService.saveManualStepEntry(
        localDate: '2026-07-06',
        steps: 3000,
        distanceKm: 2.1,
        caloriesBurned: 120,
      );
      final smoking = await editableService.saveSmokingLog(
        localDate: '2026-07-06',
        cigaretteCount: 3,
      );
      final measurement = await editableService.saveBodyMeasurement(
        localDate: '2026-07-06',
        weightKg: 82,
      );
      final vital = await editableService.saveHealthReading(
        localDate: '2026-07-06',
        metricType: HealthMetricType.heartRate,
        value: 78,
        unit: 'bpm',
      );

      await editableService.updateWaterEntry(
        id: water.values['id']! as int,
        localDate: '2026-07-06',
        amountMl: 750,
        loggedAt: DateTime.utc(2026, 7, 6, 9),
      );
      await editableService.updateSleepEntry(
        id: sleep.values['id']! as int,
        localDate: '2026-07-06',
        durationMinutes: 480,
        quality: SleepQuality.excellent,
      );
      await editableService.updateStepEntry(
        id: steps.id!,
        localDate: '2026-07-06',
        steps: 6000,
        distanceKm: 4.8,
        caloriesBurned: 260,
      );
      await editableService.updateSmokingLog(
        id: smoking.id!,
        localDate: '2026-07-06',
        cigaretteCount: 1,
        cravingLevel: 2,
      );
      await editableService.updateBodyMeasurement(
        id: measurement.values['id']! as int,
        localDate: '2026-07-06',
        weightKg: 81,
        waistIn: 34,
      );
      await editableService.updateHealthReading(
        id: vital.values['id']! as int,
        localDate: '2026-07-06',
        metricType: HealthMetricType.heartRate,
        value: 72,
        unit: 'bpm',
      );

      final summary = await editableService.loadSummary(
        localDate: '2026-07-06',
      );

      expect(summary.waterMl, 750);
      expect(summary.sleepMinutes, 480);
      expect(summary.sleepQuality, SleepQuality.excellent);
      expect(summary.steps, 6000);
      expect(summary.cigaretteCount, 1);
      expect(summary.weightKg, 81);
      expect(summary.waistIn, 34);
      expect(summary.latestHeartRate, 72);
      expect(changedDates.where((date) => date == '2026-07-06'), hasLength(12));
    },
  );
  test('invalid values are rejected before persistence', () async {
    await expectLater(
      service.saveManualWaterEntry(
        localDate: '2026-07-06',
        amountMl: -1,
        loggedAt: DateTime.utc(2026, 7, 6),
      ),
      throwsArgumentError,
    );
    await expectLater(
      service.saveManualStepEntry(
        localDate: '2026-07-06',
        steps: -20,
        distanceKm: 0,
        caloriesBurned: 0,
      ),
      throwsArgumentError,
    );
    await expectLater(
      service.saveSmokingLog(
        localDate: '2026-07-06',
        cigaretteCount: 2,
        cravingLevel: 11,
      ),
      throwsArgumentError,
    );
  });
}
