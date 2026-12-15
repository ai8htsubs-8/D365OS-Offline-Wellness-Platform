import 'package:d365_ritual_os/core/appearance/appearance.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/nutrition_log_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/progress_photo_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/exercise/exercise.dart' as exercise;
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/knowledge/repositories/knowledge_repository.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/planning/planning.dart';
import 'package:d365_ritual_os/core/recovery/recovery.dart';
import 'package:d365_ritual_os/core/transformation/transformation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late Database db;
  late AppSettingsRepository settingsRepository;
  late RitualTaskRepository taskRepository;
  late NutritionLogRepository nutritionLogRepository;
  late exercise.WorkoutSessionRepository workoutRepository;
  late PlanningService planningService;
  late HealthEngineService healthService;
  late NutritionEngineService nutritionService;
  late AppearanceEngineService appearanceService;
  late RecoverySnapshotRepository recoveryRepository;
  late RecoveryEngineService recoveryService;
  late DisciplineEngineService disciplineService;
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
    workoutRepository = exercise.WorkoutSessionRepository(db);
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
    appearanceService = AppearanceEngineService(
      snapshotRepository: AppearanceSnapshotRepository(db),
      routineLogRepository: AppearanceRoutineLogRepository(db),
      photoRepository: AppearanceProgressPhotoRepository(
        ProgressPhotoRepository(db),
      ),
    );
    recoveryRepository = RecoverySnapshotRepository(db);
    recoveryService = RecoveryEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      nutritionEngineService: nutritionService,
      workoutRepository: workoutRepository,
      taskRepository: taskRepository,
      snapshotRepository: recoveryRepository,
      appearanceEngineService: appearanceService,
    );
    disciplineService = DisciplineEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      taskRepository: taskRepository,
      snapshotRepository: DisciplineSnapshotRepository(db),
      recoveryEngineService: recoveryService,
    );
    transformationService = TransformationEngineService(
      planningService: planningService,
      disciplineEngineService: disciplineService,
      healthEngineService: healthService,
      nutritionEngineService: nutritionService,
      workoutRepository: workoutRepository,
      snapshotRepository: TransformationSnapshotRepository(db),
      appearanceEngineService: appearanceService,
      recoveryEngineService: recoveryService,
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

  test('migration v8 creates recovery snapshot storage', () async {
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    final tableNames = tables.map((row) => row['name'] as String).toSet();
    final indexNames = indexes.map((row) => row['name'] as String).toSet();

    expect(D365DatabaseSchema.version, 10);
    expect(tableNames, contains('recovery_snapshots'));
    expect(D365DatabaseSchema.requiredTables, contains('recovery_snapshots'));
    expect(
      D365DatabaseSchema.requiredIndexes,
      containsAll(<String>{
        'idx_recovery_snapshots_date',
        'idx_recovery_snapshots_score',
        'idx_recovery_snapshots_status',
      }),
    );
    expect(
      indexNames,
      containsAll(<String>{
        'idx_recovery_snapshots_date',
        'idx_recovery_snapshots_score',
        'idx_recovery_snapshots_status',
      }),
    );
  });

  test(
    'calculates recovery score, readiness, factors, and persistence',
    () async {
      await _seedHighRecoveryDay(
        healthService: healthService,
        nutritionService: nutritionService,
        workoutRepository: workoutRepository,
        planningService: planningService,
        taskRepository: taskRepository,
        appearanceService: appearanceService,
      );

      final snapshot = await recoveryService.generateTodaySnapshot(
        localDate: '2026-07-06',
      );
      final loaded = await recoveryRepository.getByDate('2026-07-06');

      expect(snapshot.localDate, '2026-07-06');
      expect(snapshot.score.overall, greaterThan(65));
      expect(snapshot.score.readiness, greaterThan(65));
      expect(snapshot.readiness.downgradeWorkoutIntensity, isFalse);
      expect(
        snapshot.status,
        anyOf(RecoveryStatus.good, RecoveryStatus.excellent),
      );
      expect(snapshot.category, snapshot.status);
      expect(snapshot.trend, anyOf(RecoveryTrend.steady, RecoveryTrend.rising));
      expect(snapshot.nextRecoveryAction, isNotEmpty);
      expect(snapshot.recommendations, isNotEmpty);
      expect(
        snapshot.factors.map((item) => item.type),
        containsAll(RecoveryFactorType.values),
      );
      expect(loaded, isNotNull);
      expect(loaded!.score.overall, closeTo(snapshot.score.overall, 0.01));
    },
  );

  test(
    'generates warnings and recommendations for low recovery state',
    () async {
      await healthService.saveSmokingLog(
        localDate: '2026-07-05',
        cigaretteCount: 1,
      );
      await healthService.saveSmokingLog(
        localDate: '2026-07-06',
        cigaretteCount: 5,
      );

      final snapshot = await recoveryService.generateTodaySnapshot(
        localDate: '2026-07-06',
      );
      final warningText = snapshot.warnings.map((item) => item.title).join(' ');
      final recommendationText = snapshot.recommendations
          .map((item) => item.message)
          .join(' ')
          .toLowerCase();

      expect(snapshot.score.overall, lessThan(50));
      expect(snapshot.readiness.downgradeWorkoutIntensity, isTrue);
      expect(
        snapshot.status,
        anyOf(RecoveryStatus.poor, RecoveryStatus.critical),
      );
      expect(warningText, contains('Poor sleep'));
      expect(warningText, contains('Low hydration'));
      expect(warningText, contains('High smoking'));
      expect(warningText, contains('Incomplete nutrition'));
      expect(recommendationText, contains('water'));
      expect(recommendationText, contains('sleep'));
    },
  );

  test(
    'refreshes after health, workout, nutrition, smoking, and appearance changes',
    () async {
      final empty = await recoveryService.generateTodaySnapshot(
        localDate: '2026-07-06',
      );

      await healthService.saveManualWaterEntry(
        localDate: '2026-07-06',
        amountMl: 3000,
        loggedAt: DateTime.utc(2026, 7, 6, 9),
      );
      final afterHealth = await recoveryService.refreshAfterHealthChange(
        localDate: '2026-07-06',
      );

      await nutritionService.quickLogFood(
        localDate: '2026-07-06',
        mealType: MealType.breakfast,
        foodName: 'Protein Shake',
        quantity: 1,
      );
      final afterNutrition = await recoveryService.refreshAfterNutritionChange(
        localDate: '2026-07-06',
      );

      await workoutRepository.createSession(
        exercise.WorkoutSession(
          plan: exercise.WorkoutPlanTemplates.byIdentifier('beginner'),
          scheduledDate: '2026-07-06',
          status: exercise.WorkoutSessionStatus.completed,
          records: const <exercise.ExerciseRecord>[],
          summary: const exercise.WorkoutSummary(
            durationMinutes: 35,
            estimatedCalories: 260,
            estimatedSteps: 3000,
            estimatedDistanceKm: 2.1,
            totalExercises: 5,
            completedExercises: 5,
          ),
        ),
      );
      final afterWorkout = await recoveryService.refreshAfterWorkoutChange(
        localDate: '2026-07-06',
      );

      await healthService.saveSmokingLog(
        localDate: '2026-07-06',
        cigaretteCount: 0,
      );
      final afterSmoking = await recoveryService.refreshAfterSmokingUpdate(
        localDate: '2026-07-06',
      );

      await appearanceService.recordBuzzCut(localDate: '2026-07-06');
      final afterAppearance = await recoveryService
          .refreshAfterAppearanceChange(localDate: '2026-07-06');

      expect(
        afterHealth.factor(RecoveryFactorType.hydration).score,
        greaterThan(empty.factor(RecoveryFactorType.hydration).score),
      );
      expect(
        afterNutrition.factor(RecoveryFactorType.nutrition).score,
        greaterThan(empty.factor(RecoveryFactorType.nutrition).score),
      );
      expect(
        afterWorkout.factor(RecoveryFactorType.workoutCompletion).score,
        greaterThan(empty.factor(RecoveryFactorType.workoutCompletion).score),
      );
      expect(
        afterSmoking.factor(RecoveryFactorType.smoking).score,
        greaterThan(empty.factor(RecoveryFactorType.smoking).score),
      );
      expect(
        afterAppearance.factor(RecoveryFactorType.appearance).score,
        greaterThan(empty.factor(RecoveryFactorType.appearance).score),
      );
      expect(
        (await recoveryRepository.getByDate('2026-07-06'))!.score.overall,
        closeTo(afterAppearance.score.overall, 0.01),
      );
    },
  );

  test(
    'feeds recovery into Planning guidance, Discipline, and Transformation',
    () async {
      final plan = await planningService.ensureTodayPlan(
        today: DateTime.utc(2026, 7, 6, 10),
      );
      final recovery = await recoveryService.generateTodaySnapshot(
        localDate: '2026-07-06',
      );
      final guidance = recoveryService.planningGuidance(recovery);
      final afterPlan = await planningService.ensureTodayPlan(
        today: DateTime.utc(2026, 7, 6, 10),
      );

      final discipline = await disciplineService.loadSnapshotForPlan(
        plan: plan,
      );
      final transformation = await transformationService.generateTodaySnapshot(
        localDate: '2026-07-06',
      );

      expect(guidance.shouldDowngradeWorkoutIntensity, isTrue);
      expect(afterPlan.id, plan.id);
      expect(discipline.recoveryScore, closeTo(recovery.score.overall, 0.01));
      expect(
        transformation.recoveryScore,
        closeTo(recovery.score.overall, 0.01),
      );
      expect(
        transformation.recommendations.map((item) => item.title),
        contains('Recovery'),
      );
      expect(
        transformation.warnings.map((item) => item.source),
        contains('recovery'),
      );
    },
  );
}

Future<void> _seedHighRecoveryDay({
  required HealthEngineService healthService,
  required NutritionEngineService nutritionService,
  required exercise.WorkoutSessionRepository workoutRepository,
  required PlanningService planningService,
  required RitualTaskRepository taskRepository,
  required AppearanceEngineService appearanceService,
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
  final plan = await planningService.ensureTodayPlan(
    today: DateTime.utc(2026, 7, 6, 10),
  );
  final tasks = await taskRepository.getByDate(plan.planDate);
  for (final task in tasks) {
    await taskRepository.update(
      task.copyWith(
        status: TaskStatus.completed,
        completedAt: DateTime.utc(2026, 7, 6, 10).toIso8601String(),
      ),
    );
  }
  await workoutRepository.createSession(
    exercise.WorkoutSession(
      plan: exercise.WorkoutPlanTemplates.byIdentifier('beginner'),
      scheduledDate: '2026-07-06',
      status: exercise.WorkoutSessionStatus.completed,
      records: const <exercise.ExerciseRecord>[],
      summary: const exercise.WorkoutSummary(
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
  await appearanceService.recordBuzzCut(localDate: '2026-07-06');
  await appearanceService.completeRoutine(
    localDate: '2026-07-06',
    category: AppearanceCategory.beard,
    action: 'trim',
  );
  await appearanceService.saveProgressPhoto(
    localDate: '2026-07-06',
    photoType: AppearancePhotoType.front,
    filePath: r'E:\D365OS\photos\front.jpg',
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
