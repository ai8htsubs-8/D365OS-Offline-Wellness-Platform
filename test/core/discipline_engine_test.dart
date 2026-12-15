import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/knowledge/repositories/knowledge_repository.dart';
import 'package:d365_ritual_os/core/planning/planning.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late Database db;
  late AppSettingsRepository settingsRepository;
  late RitualTaskRepository taskRepository;
  late PlanningService planningService;
  late HealthEngineService healthService;
  late DisciplineSnapshotRepository snapshotRepository;
  late DisciplineEngineService disciplineService;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    db = database.requireOpenDatabase();
    settingsRepository = AppSettingsRepository(db);
    taskRepository = RitualTaskRepository(db);
    planningService = _createPlanningService(
      db: db,
      settingsRepository: settingsRepository,
      taskRepository: taskRepository,
    );
    healthService = _createHealthService(
      db: db,
      taskRepository: taskRepository,
    );
    snapshotRepository = DisciplineSnapshotRepository(db);
    disciplineService = DisciplineEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      taskRepository: taskRepository,
      snapshotRepository: snapshotRepository,
    );
    await settingsRepository.setValue(
      'journey_start_date',
      '2026-07-01',
      valueType: 'date',
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('migration v3 creates discipline snapshot history storage', () async {
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final tableNames = rows.map((row) => row['name'] as String).toSet();

    expect(D365DatabaseSchema.version, 10);
    expect(tableNames, contains('discipline_snapshots'));
    expect(D365DatabaseSchema.requiredTables, contains('discipline_snapshots'));
    expect(
      D365DatabaseSchema.requiredIndexes,
      contains('idx_discipline_snapshots_date'),
    );
  });

  test(
    'scores movement, hydration, sleep, smoking, tasks, and overall snapshot',
    () async {
      await healthService.saveManualStepEntry(
        localDate: '2026-07-06',
        steps: 4000,
        distanceKm: 3.2,
        caloriesBurned: 180,
      );
      await healthService.saveManualWaterEntry(
        localDate: '2026-07-06',
        amountMl: 1500,
        loggedAt: DateTime.utc(2026, 7, 6, 9),
      );
      await healthService.saveManualSleepEntry(
        localDate: '2026-07-06',
        durationMinutes: 420,
        quality: SleepQuality.good,
      );
      await healthService.saveSmokingLog(
        localDate: '2026-07-05',
        cigaretteCount: 8,
      );
      await healthService.saveSmokingLog(
        localDate: '2026-07-06',
        cigaretteCount: 5,
      );

      final snapshot = await disciplineService.loadTodaySnapshot(
        today: DateTime.utc(2026, 7, 6, 9, 30),
      );

      expect(snapshot.date, '2026-07-06');
      expect(snapshot.movementScore, closeTo(50, 0.01));
      expect(snapshot.hydrationScore, closeTo(50, 0.01));
      expect(snapshot.sleepScore, closeTo(100, 0.01));
      expect(snapshot.smokingScore, closeTo(100, 0.01));
      expect(snapshot.completionScore, closeTo(snapshot.routineScore, 0.01));
      expect(snapshot.overallScore, inInclusiveRange(0, 100));
      expect(
        snapshot.overallScore,
        closeTo(
          DisciplineScoreWeights.defaults.weightedOverall(snapshot),
          0.01,
        ),
      );
    },
  );

  test(
    'calculates today, 7-day, 30-day, current streak, and longest streak',
    () async {
      for (final entry in <MapEntry<String, double>>[
        const MapEntry<String, double>('2026-07-01', 85),
        const MapEntry<String, double>('2026-07-02', 62),
        const MapEntry<String, double>('2026-07-03', 78),
        const MapEntry<String, double>('2026-07-04', 81),
        const MapEntry<String, double>('2026-07-05', 82),
      ]) {
        await snapshotRepository.save(_snapshot(entry.key, entry.value));
      }

      final consistency = await disciplineService.calculateConsistency(
        localDate: '2026-07-06',
        todayOverallScore: 74,
      );

      expect(consistency.todaySuccess, isTrue);
      expect(consistency.sevenDaySuccessRate, closeTo(5 / 6, 0.001));
      expect(consistency.thirtyDaySuccessRate, closeTo(5 / 6, 0.001));
      expect(consistency.currentStreak, 4);
      expect(consistency.longestStreak, 4);
    },
  );

  test(
    'generates deterministic priority, warnings, and recommendations',
    () async {
      final empty = await disciplineService.loadTodaySnapshot(
        today: DateTime.utc(2026, 7, 6, 9, 30),
      );

      expect(empty.nextPriority, 'Drink water');
      expect(empty.warnings, contains('No health data entered.'));
      expect(empty.warnings, contains('Hydration below 30%.'));
      expect(empty.warnings, contains('No sleep recorded.'));
      expect(empty.warnings, contains('No movement logged.'));
      expect(
        empty.recommendations,
        contains('Logging sleep will complete your recovery record.'),
      );

      await healthService.saveManualStepEntry(
        localDate: '2026-07-06',
        steps: 6000,
        distanceKm: 4.8,
        caloriesBurned: 260,
      );
      await healthService.saveManualWaterEntry(
        localDate: '2026-07-06',
        amountMl: 3000,
        loggedAt: DateTime.utc(2026, 7, 6, 10),
      );
      await healthService.saveManualSleepEntry(
        localDate: '2026-07-06',
        durationMinutes: 420,
        quality: SleepQuality.good,
      );

      final movement = await disciplineService.loadTodaySnapshot(
        today: DateTime.utc(2026, 7, 6, 10, 30),
      );

      expect(movement.nextPriority, 'Finish walk');
      expect(
        movement.recommendations,
        contains(
          "Walking for another 20 minutes will complete today's movement goal.",
        ),
      );
    },
  );

  test('persists generated snapshots into local history', () async {
    final generated = await disciplineService.loadTodaySnapshot(
      today: DateTime.utc(2026, 7, 6, 9, 30),
    );

    final persisted = await snapshotRepository.getByDate('2026-07-06');

    expect(persisted, isNotNull);
    expect(persisted!.date, generated.date);
    expect(persisted.overallScore, generated.overallScore);
  });
}

PlanningService _createPlanningService({
  required Database db,
  required AppSettingsRepository settingsRepository,
  required RitualTaskRepository taskRepository,
}) {
  final knowledgeRepository = DefaultKnowledgeRepository();
  final coordinator = DailyPlanningCoordinator(
    journeyStateService: JourneyStateService(
      settingsRepository: settingsRepository,
      knowledgeRepository: knowledgeRepository,
    ),
    phaseEngine: PhaseEngine(knowledgeRepository: knowledgeRepository),
    missionGenerator: MissionGenerator(
      knowledgeRepository: knowledgeRepository,
    ),
    routineGenerator: RoutineGenerator(
      knowledgeRepository: knowledgeRepository,
    ),
    taskGenerator: TaskGenerator(
      knowledgeRepository: knowledgeRepository,
      taskRepository: taskRepository,
    ),
    ruleEngine: PlanningRuleEngine(knowledgeRepository: knowledgeRepository),
    executionPlanService: ExecutionPlanService(
      knowledgeRepository: knowledgeRepository,
      missionRepository: MissionInstanceRepository(db),
      routineRepository: RoutineInstanceRepository(db),
      executionPlanRepository: ExecutionPlanRepository(db),
    ),
  );
  return PlanningService(coordinator: coordinator);
}

HealthEngineService _createHealthService({
  required Database db,
  required RitualTaskRepository taskRepository,
}) {
  return HealthEngineService(
    settingsRepository: AppSettingsRepository(db),
    waterRepository: WaterLogRepository(db),
    sleepRepository: SleepLogRepository(db),
    stepRepository: StepLogRepository(db),
    smokingRepository: SmokingLogRepository(db),
    measurementRepository: BodyMeasurementRepository(db),
    healthReadingRepository: HealthReadingRepository(db),
    taskRepository: taskRepository,
  );
}

DisciplineSnapshot _snapshot(String date, double overallScore) {
  return DisciplineSnapshot(
    date: date,
    overallScore: overallScore,
    movementScore: overallScore,
    hydrationScore: overallScore,
    sleepScore: overallScore,
    nutritionScore: overallScore,
    appearanceScore: overallScore,
    smokingScore: overallScore,
    routineScore: overallScore,
    missionScore: overallScore,
    completionScore: overallScore,
    consistencyScore: overallScore,
    warnings: const <String>[],
    recommendations: const <String>[],
    nextPriority: 'Maintain discipline',
    todaySuccess: overallScore >= 70,
    sevenDaySuccessRate: 0,
    thirtyDaySuccessRate: 0,
    currentStreak: 0,
    longestStreak: 0,
  );
}
