import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/nutrition_log_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/exercise/exercise.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/knowledge/repositories/knowledge_repository.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/planning/planning.dart';
import 'package:d365_ritual_os/core/transformation/transformation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late Database db;
  late AppSettingsRepository settingsRepository;
  late RitualTaskRepository taskRepository;
  late NutritionLogRepository nutritionLogRepository;
  late WorkoutSessionRepository workoutRepository;
  late PlanningService planningService;
  late HealthEngineService healthService;
  late NutritionEngineService nutritionService;
  late DisciplineEngineService disciplineService;
  late TransformationSnapshotRepository transformationRepository;
  late TransformationEngineService transformationService;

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
    nutritionLogRepository = NutritionLogRepository(db);
    workoutRepository = WorkoutSessionRepository(db);
    planningService = _createPlanningService(
      db: db,
      settingsRepository: settingsRepository,
      taskRepository: taskRepository,
    );
    healthService = _createHealthService(
      db: db,
      taskRepository: taskRepository,
      nutritionLogRepository: nutritionLogRepository,
    );
    nutritionService = NutritionEngineService(
      settingsRepository: settingsRepository,
      nutritionRepository: NutritionEngineRepository(nutritionLogRepository),
      taskRepository: taskRepository,
      planningService: planningService,
      workoutRepository: workoutRepository,
    );
    disciplineService = DisciplineEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      taskRepository: taskRepository,
      snapshotRepository: DisciplineSnapshotRepository(db),
    );
    transformationRepository = TransformationSnapshotRepository(db);
    transformationService = TransformationEngineService(
      planningService: planningService,
      disciplineEngineService: disciplineService,
      healthEngineService: healthService,
      nutritionEngineService: nutritionService,
      workoutRepository: workoutRepository,
      snapshotRepository: transformationRepository,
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

  test('migration v8 keeps transformation snapshot storage', () async {
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    final tableNames = tables.map((row) => row['name'] as String).toSet();
    final indexNames = indexes.map((row) => row['name'] as String).toSet();

    expect(D365DatabaseSchema.version, 10);
    expect(tableNames, contains('transformation_snapshots'));
    expect(
      D365DatabaseSchema.requiredTables,
      contains('transformation_snapshots'),
    );
    expect(
      D365DatabaseSchema.requiredIndexes,
      containsAll(<String>{
        'idx_transformation_snapshots_date',
        'idx_transformation_snapshots_overall_score',
        'idx_transformation_snapshots_risk_level',
      }),
    );
    expect(
      indexNames,
      containsAll(<String>{
        'idx_transformation_snapshots_date',
        'idx_transformation_snapshots_overall_score',
        'idx_transformation_snapshots_risk_level',
      }),
    );
  });

  test('generates a daily snapshot from existing engine outputs', () async {
    await _seedHealthyDay(
      healthService: healthService,
      nutritionService: nutritionService,
      workoutRepository: workoutRepository,
      planningService: planningService,
      taskRepository: taskRepository,
    );

    final plan = await planningService.ensureTodayPlan(
      today: DateTime.utc(2026, 7, 6, 10),
    );
    final discipline = await disciplineService.loadSnapshotForPlan(plan: plan);
    final health = await healthService.loadSummary(localDate: '2026-07-06');
    final nutrition = await nutritionService.loadSummary(
      localDate: '2026-07-06',
    );
    final snapshot = await transformationService.loadTodaySnapshot(
      today: DateTime.utc(2026, 7, 6, 10),
    );

    expect(snapshot.date, '2026-07-06');
    expect(snapshot.disciplineScore, closeTo(discipline.overallScore, 0.01));
    expect(
      snapshot.healthScore,
      closeTo(health.overallHealthCompletionPercent * 100, 0.01),
    );
    expect(snapshot.nutritionScore, closeTo(nutrition.score, 0.01));
    expect(snapshot.exerciseScore, closeTo(100, 0.01));
    expect(snapshot.appearanceScore, closeTo(discipline.appearanceScore, 0.01));
    expect(snapshot.overallTransformationScore, inInclusiveRange(0, 100));
    expect(snapshot.readinessScore, inInclusiveRange(0, 100));
    expect(snapshot.momentumScore, inInclusiveRange(0, 100));
    expect(snapshot.riskLevel.level, TransformationRiskLevel.low);
    expect(snapshot.nextBestAction.title, isNotEmpty);
    expect(snapshot.recommendations, isNotEmpty);
  });

  test(
    'calculates adherence, readiness, risk, and next action deterministically',
    () async {
      final empty = await transformationService.loadTodaySnapshot(
        today: DateTime.utc(2026, 7, 6, 8),
      );

      expect(empty.adherenceScore, inInclusiveRange(0, 100));
      expect(empty.readinessScore, lessThan(50));
      expect(
        empty.riskLevel.level,
        anyOf(TransformationRiskLevel.high, TransformationRiskLevel.critical),
      );
      expect(empty.nextBestAction.title, 'Drink water');
      expect(
        empty.warnings.map((signal) => signal.message).join(' '),
        contains('No health data entered'),
      );

      await _seedHealthyDay(
        healthService: healthService,
        nutritionService: nutritionService,
        workoutRepository: workoutRepository,
        planningService: planningService,
        taskRepository: taskRepository,
      );
      final refreshed = await transformationService
          .refreshSnapshotAfterHealthChange(localDate: '2026-07-06');

      expect(refreshed.readinessScore, greaterThan(empty.readinessScore));
      expect(refreshed.riskLevel.level, TransformationRiskLevel.low);
      expect(refreshed.nextBestAction.title, isNotEmpty);
    },
  );

  test(
    'calculates weekly momentum from persisted transformation history',
    () async {
      for (final entry in const <MapEntry<String, double>>[
        MapEntry<String, double>('2026-07-01', 50),
        MapEntry<String, double>('2026-07-02', 55),
        MapEntry<String, double>('2026-07-03', 58),
        MapEntry<String, double>('2026-07-04', 62),
        MapEntry<String, double>('2026-07-05', 64),
      ]) {
        await transformationRepository.save(_snapshot(entry.key, entry.value));
      }

      final momentum = await transformationService.calculateMomentum(
        localDate: '2026-07-06',
        currentScore: 80,
      );

      expect(momentum.trend, TransformationTrend.rising);
      expect(momentum.score, greaterThan(60));
      expect(momentum.weeklyAverage, closeTo(57.8, 0.01));
    },
  );

  test('persists and reloads snapshots by local date', () async {
    final saved = await transformationService.persistSnapshot(
      _snapshot('2026-07-06', 72),
    );
    final loaded = await transformationRepository.getByDate('2026-07-06');

    expect(saved.id, isNotNull);
    expect(loaded, isNotNull);
    expect(loaded!.date, '2026-07-06');
    expect(loaded.overallTransformationScore, closeTo(72, 0.01));
    expect(loaded.nextBestAction.title, 'Maintain discipline');
  });

  test('refreshes after nutrition and workout changes', () async {
    final before = await transformationService.loadTodaySnapshot(
      today: DateTime.utc(2026, 7, 6, 8),
    );
    await nutritionService.quickLogFood(
      localDate: '2026-07-06',
      mealType: MealType.breakfast,
      foodName: 'Protein Shake',
      quantity: 1,
    );
    final afterNutrition = await transformationService
        .refreshSnapshotAfterNutritionChange(localDate: '2026-07-06');

    final workoutService = WorkoutEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      taskRepository: taskRepository,
      workoutRepository: workoutRepository,
    );
    final session = await workoutService.createSession(
      plan: WorkoutPlanTemplates.byIdentifier('beginner'),
      scheduledDate: '2026-07-06',
    );
    await workoutService.startSession(
      sessionId: session.id!,
      startedAt: DateTime.utc(2026, 7, 6, 7),
    );
    await workoutService.finishSession(
      sessionId: session.id!,
      finishedAt: DateTime.utc(2026, 7, 6, 7, 35),
    );
    final afterWorkout = await transformationService
        .refreshSnapshotAfterWorkoutChange(localDate: '2026-07-06');

    expect(afterNutrition.nutritionScore, greaterThan(before.nutritionScore));
    expect(afterWorkout.exerciseScore, greaterThan(before.exerciseScore));
    expect(
      (await transformationRepository.getByDate(
        '2026-07-06',
      ))!.overallTransformationScore,
      afterWorkout.overallTransformationScore,
    );
  });
}

Future<void> _seedHealthyDay({
  required HealthEngineService healthService,
  required NutritionEngineService nutritionService,
  required WorkoutSessionRepository workoutRepository,
  required PlanningService planningService,
  required RitualTaskRepository taskRepository,
}) async {
  await healthService.saveManualStepEntry(
    localDate: '2026-07-06',
    steps: 8000,
    distanceKm: 6.4,
    caloriesBurned: 360,
  );
  await healthService.saveManualWaterEntry(
    localDate: '2026-07-06',
    amountMl: 3000,
    loggedAt: DateTime.utc(2026, 7, 6, 9),
  );
  await healthService.saveManualSleepEntry(
    localDate: '2026-07-06',
    durationMinutes: 420,
    quality: SleepQuality.good,
  );
  await healthService.saveSmokingLog(
    localDate: '2026-07-06',
    cigaretteCount: 0,
  );
  await nutritionService.quickLogFood(
    localDate: '2026-07-06',
    mealType: MealType.breakfast,
    foodName: 'Protein Shake',
    quantity: 1,
  );
  await nutritionService.quickLogFood(
    localDate: '2026-07-06',
    mealType: MealType.lunch,
    foodName: 'Chicken',
    quantity: 2,
  );
  await planningService.ensureTodayPlan(today: DateTime.utc(2026, 7, 6, 10));
  final tasks = await taskRepository.getByDate('2026-07-06');
  for (final task in tasks) {
    await taskRepository.update(
      task.copyWith(
        status: TaskStatus.completed,
        completedAt: DateTime.utc(2026, 7, 6, 10).toIso8601String(),
      ),
    );
  }

  await workoutRepository.createSession(
    WorkoutSession(
      plan: WorkoutPlanTemplates.byIdentifier('beginner'),
      scheduledDate: '2026-07-06',
      status: WorkoutSessionStatus.completed,
      records: const <ExerciseRecord>[],
      summary: const WorkoutSummary(
        durationMinutes: 35,
        estimatedCalories: 260,
        estimatedSteps: 3000,
        estimatedDistanceKm: 2.1,
        totalExercises: 5,
        completedExercises: 5,
      ),
      startedAt: DateTime.utc(2026, 7, 6, 7).toIso8601String(),
      finishedAt: DateTime.utc(2026, 7, 6, 7, 35).toIso8601String(),
    ),
  );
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
  required NutritionLogRepository nutritionLogRepository,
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
    nutritionLogRepository: nutritionLogRepository,
  );
}

TransformationSnapshot _snapshot(String date, double score) {
  return TransformationSnapshot(
    date: date,
    overallTransformationScore: score,
    disciplineScore: score,
    healthScore: score,
    exerciseScore: score,
    nutritionScore: score,
    recoveryScore: score,
    appearanceScore: score,
    adherenceScore: score,
    momentumScore: score,
    readinessScore: score,
    riskLevel: const TransformationRisk(
      level: TransformationRiskLevel.low,
      label: 'Low',
      message: 'Stable transformation day.',
    ),
    nextBestAction: const TransformationNextAction(
      title: 'Maintain discipline',
      description: 'Continue the current plan.',
      source: 'discipline',
      priority: 1,
    ),
    warnings: const <TransformationSignal>[],
    recommendations: const <TransformationRecommendation>[
      TransformationRecommendation(
        title: 'Continue',
        message: 'Keep the day aligned with the plan.',
        priority: 1,
      ),
    ],
  );
}
