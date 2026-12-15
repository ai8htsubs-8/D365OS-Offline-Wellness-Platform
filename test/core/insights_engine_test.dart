import 'package:d365_ritual_os/core/appearance/appearance.dart';
import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/models/sleep_log_model.dart';
import 'package:d365_ritual_os/core/database/models/smoking_log_model.dart';
import 'package:d365_ritual_os/core/database/models/step_log_model.dart';
import 'package:d365_ritual_os/core/database/models/water_log_model.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/nutrition_log_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/recovery/recovery.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/insights/insights.dart';
import 'package:d365_ritual_os/core/transformation/transformation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late sqflite.Database db;
  late DisciplineSnapshotRepository disciplineRepository;
  late RecoverySnapshotRepository recoveryRepository;
  late AppearanceSnapshotRepository appearanceRepository;
  late TransformationSnapshotRepository transformationRepository;
  late InsightSnapshotRepository insightRepository;
  late NutritionEngineRepository nutritionRepository;
  late HealthEngineService healthService;
  late InsightsEngineService insightsService;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    db = database.requireOpenDatabase();
    disciplineRepository = DisciplineSnapshotRepository(db);
    recoveryRepository = RecoverySnapshotRepository(db);
    appearanceRepository = AppearanceSnapshotRepository(db);
    transformationRepository = TransformationSnapshotRepository(db);
    insightRepository = InsightSnapshotRepository(db);
    nutritionRepository = NutritionEngineRepository(NutritionLogRepository(db));
    healthService = HealthEngineService(
      settingsRepository: AppSettingsRepository(db),
      waterRepository: WaterLogRepository(db),
      sleepRepository: SleepLogRepository(db),
      stepRepository: StepLogRepository(db),
      smokingRepository: SmokingLogRepository(db),
      measurementRepository: BodyMeasurementRepository(db),
      healthReadingRepository: HealthReadingRepository(db),
      taskRepository: RitualTaskRepository(db),
      nutritionLogRepository: NutritionLogRepository(db),
    );
    insightsService = InsightsEngineService(
      disciplineRepository: disciplineRepository,
      recoveryRepository: recoveryRepository,
      appearanceRepository: appearanceRepository,
      transformationRepository: transformationRepository,
      nutritionRepository: nutritionRepository,
      workoutRepository: null,
      healthEngineService: healthService,
      snapshotRepository: insightRepository,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('migration v8 creates insight snapshot storage', () async {
    expect(D365DatabaseSchema.version, 10);

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final tableNames = tables.map((row) => row['name'] as String).toSet();
    expect(tableNames, contains('insight_snapshots'));

    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    final indexNames = indexes.map((row) => row['name'] as String).toSet();
    expect(indexNames, contains('idx_insight_snapshots_date'));
    expect(indexNames, contains('idx_insight_snapshots_category'));
    expect(indexNames, contains('idx_insight_snapshots_severity'));
  });

  test('calculates trend direction and current streak', () {
    const calculator = InsightsTrendCalculator();

    expect(
      calculator.direction(const <double>[82, 78, 73, 69]),
      InsightTrend.declining,
    );
    expect(
      calculator.direction(const <double>[55, 58, 63, 68]),
      InsightTrend.improving,
    );
    expect(
      calculator.direction(const <double>[70, 71, 70, 72]),
      InsightTrend.stable,
    );
    expect(
      calculator.currentStreak(const <bool>[
        true,
        true,
        false,
        true,
        true,
        true,
      ]),
      3,
    );
  });

  test('detects deterministic patterns and maps recommendations', () {
    const detector = InsightPatternDetector();
    final patterns = detector.detect(
      const InsightPatternInput(
        disciplineScores: <double>[86, 78, 70],
        hydrationScores: <double>[42, 38, 35, 45, 40],
        recoveryScores: <double>[45, 51, 58, 66],
        smokingCounts: <double>[1, 2, 3],
        workoutAdherenceScores: <double>[50, 58, 66],
        nutritionScores: <double>[54, 63, 74],
        appearanceScores: <double>[80, 72, 45],
        sleepScores: <double>[85, 74, 60],
        transformationScores: <double>[72, 72, 71, 72, 71],
        journeyConsistencyScores: <double>[50, 58, 68],
      ),
    );

    final identifiers = patterns.map((item) => item.identifier).toSet();
    expect(identifiers, contains('discipline_declining_3_days'));
    expect(identifiers, contains('hydration_low_5_days'));
    expect(identifiers, contains('recovery_improving'));
    expect(identifiers, contains('smoking_increasing'));
    expect(identifiers, contains('workout_adherence_improving'));
    expect(identifiers, contains('nutrition_improving'));
    expect(identifiers, contains('appearance_routines_missed'));
    expect(identifiers, contains('sleep_declining'));
    expect(identifiers, contains('transformation_plateau'));
    expect(identifiers, contains('journey_consistency_improving'));

    final recommendations = InsightRecommendationGenerator().recommendations(
      patterns,
    );
    expect(
      recommendations.map((item) => item.message),
      contains('Increase hydration.'),
    );
    expect(
      recommendations.map((item) => item.message),
      contains('Recover before intense workout.'),
    );
  });

  test(
    'generates, persists, and reads insight snapshots without upstream writes',
    () async {
      await _seedInsightHistory(
        disciplineRepository: disciplineRepository,
        recoveryRepository: recoveryRepository,
        appearanceRepository: appearanceRepository,
        transformationRepository: transformationRepository,
        nutritionRepository: nutritionRepository,
        waterRepository: WaterLogRepository(db),
        sleepRepository: SleepLogRepository(db),
        stepRepository: StepLogRepository(db),
        smokingRepository: SmokingLogRepository(db),
      );
      final beforeTransformationCount =
          (await transformationRepository.list()).length;

      final snapshot = await insightsService.generateSnapshot(
        localDate: '2026-07-07',
      );

      expect(snapshot.localDate, '2026-07-07');
      expect(snapshot.insights, isNotEmpty);
      expect(snapshot.summary.message, isNotEmpty);
      expect(snapshot.warnings, isNotEmpty);
      expect(snapshot.recommendations, isNotEmpty);
      expect(
        snapshot.patterns.map((item) => item.identifier),
        contains('transformation_plateau'),
      );
      expect(
        snapshot.recommendations.map((item) => item.message),
        contains('Reduce smoking.'),
      );
      expect(await insightRepository.getByDate('2026-07-07'), isNotNull);
      expect(
        (await transformationRepository.list()).length,
        beforeTransformationCount,
      );
    },
  );

  test('providers expose insight snapshot and dashboard state', () async {
    final container = ProviderContainer(
      overrides: <Override>[
        d365DatabaseProvider.overrideWithValue(database),
        insightsClockProvider.overrideWithValue(() => DateTime.utc(2026, 7, 7)),
      ],
    );
    addTearDown(container.dispose);

    final snapshot = await container.read(insightSnapshotProvider.future);
    final dashboard = await container.read(insightsDashboardProvider.future);

    expect(snapshot.localDate, '2026-07-07');
    expect(dashboard.snapshot.localDate, '2026-07-07');
    expect(dashboard.latestInsights, isA<List<Insight>>());
    expect(dashboard.topRecommendations, isA<List<InsightRecommendation>>());
  });
}

Future<void> _seedInsightHistory({
  required DisciplineSnapshotRepository disciplineRepository,
  required RecoverySnapshotRepository recoveryRepository,
  required AppearanceSnapshotRepository appearanceRepository,
  required TransformationSnapshotRepository transformationRepository,
  required NutritionEngineRepository nutritionRepository,
  required WaterLogRepository waterRepository,
  required SleepLogRepository sleepRepository,
  required StepLogRepository stepRepository,
  required SmokingLogRepository smokingRepository,
}) async {
  final dates = <String>[
    '2026-07-01',
    '2026-07-02',
    '2026-07-03',
    '2026-07-04',
    '2026-07-05',
    '2026-07-06',
    '2026-07-07',
  ];
  final disciplineScores = <double>[92, 88, 84, 78, 72, 66, 60];
  final recoveryScores = <double>[42, 47, 52, 58, 64, 70, 76];
  final appearanceScores = <double>[76, 74, 70, 62, 56, 48, 42];
  final transformationScores = <double>[72, 72, 71, 72, 71, 72, 71];
  final cigarettes = <int>[1, 1, 2, 2, 3, 4, 5];

  for (var index = 0; index < dates.length; index++) {
    final date = dates[index];
    await disciplineRepository.save(
      _disciplineSnapshot(
        date: date,
        overall: disciplineScores[index],
        hydration: 42,
        sleep: (index < 3 ? 80 - (index * 5) : 45 - index).toDouble(),
        smoking: 100 - (cigarettes[index] * 10),
        streak: index + 1,
      ),
    );
    await recoveryRepository.save(
      _recoverySnapshot(date: date, score: recoveryScores[index]),
    );
    await appearanceRepository.save(
      _appearanceSnapshot(date: date, score: appearanceScores[index]),
    );
    await transformationRepository.save(
      _transformationSnapshot(date: date, score: transformationScores[index]),
    );
    await nutritionRepository.createLog(
      MealLog(
        localDate: date,
        mealType: MealType.breakfast,
        foodName: 'Eggs',
        quantity: 1,
        quantityUnit: 'serving',
        macros: MacroSummary(
          calories: 350 + (index * 90),
          proteinG: 18 + (index * 8),
          carbsG: 20,
          fatG: 12,
        ),
      ),
    );
    await waterRepository.create(
      WaterLogModel(<String, Object?>{
        'log_date': date,
        'amount_ml': 900,
        'logged_at': '${date}T08:00:00.000Z',
        'created_at': '2026-07-07T08:00:00.000Z',
        'updated_at': '2026-07-07T08:00:00.000Z',
      }),
    );
    await sleepRepository.create(
      SleepLogModel(<String, Object?>{
        'sleep_date': date,
        'duration_minutes': 360 - (index * 18),
        'sleep_quality': 2,
        'source': 'manual',
        'created_at': '2026-07-07T22:00:00.000Z',
        'updated_at': '2026-07-07T22:00:00.000Z',
      }),
    );
    await stepRepository.create(
      StepLogModel.create(
        logDate: date,
        steps: index < 5 ? 2500 : 7200,
        distanceKm: 2,
        caloriesBurned: 100,
        source: DataSource.manual,
      ),
    );
    await smokingRepository.create(
      SmokingLogModel.create(logDate: date, cigaretteCount: cigarettes[index]),
    );
  }
}

DisciplineSnapshot _disciplineSnapshot({
  required String date,
  required double overall,
  required double hydration,
  required double sleep,
  required double smoking,
  required int streak,
}) {
  return DisciplineSnapshot(
    date: date,
    overallScore: overall,
    movementScore: 65,
    hydrationScore: hydration,
    sleepScore: sleep,
    nutritionScore: 65,
    recoveryScore: 60,
    appearanceScore: 60,
    smokingScore: smoking,
    routineScore: 65,
    missionScore: 65,
    completionScore: 65,
    consistencyScore: overall,
    warnings: const <String>[],
    recommendations: const <String>[],
    nextPriority: 'Hydration',
    todaySuccess: overall >= 70,
    sevenDaySuccessRate: overall / 100,
    thirtyDaySuccessRate: overall / 100,
    currentStreak: streak,
    longestStreak: streak,
  );
}

RecoverySnapshot _recoverySnapshot({
  required String date,
  required double score,
}) {
  return RecoverySnapshot(
    localDate: date,
    score: RecoveryScore(
      overall: score,
      readiness: score,
      risk: 100 - score,
      consistency: score,
      momentum: score,
      sleep: score,
      hydration: score,
      workoutCompletion: score,
      workoutIntensity: score,
      nutrition: score,
      smoking: score,
      currentStreak: score,
      discipline: score,
      recoveryRoutine: score,
      appearance: score,
    ),
    readiness: RecoveryReadiness(
      score: score,
      status: RecoveryStatus.moderate,
      message: 'Recovery state recorded.',
      downgradeWorkoutIntensity: score < 55,
    ),
    status: RecoveryStatus.moderate,
    category: RecoveryStatus.moderate,
    factors: const <RecoveryFactor>[],
    warnings: const <RecoveryWarning>[],
    recommendations: const <RecoveryRecommendation>[],
    nextRecoveryAction: 'Recover before intense workout.',
    trend: RecoveryTrend.steady,
  );
}

AppearanceSnapshot _appearanceSnapshot({
  required String date,
  required double score,
}) {
  return AppearanceSnapshot(
    localDate: date,
    score: AppearanceScore(
      overall: score,
      routineCompletion: score,
      consistency: score,
      photoCompliance: score,
      buzzCut: score,
      beard: score,
      skinRoutineCompletion: score,
      scalpRoutineCompletion: score,
    ),
    beardProfile: BeardProfile(score: score),
    buzzCutSchedule: const BuzzCutSchedule(
      recommendedIntervalDays: 14,
      isOverdue: false,
      daysOverdue: 0,
      daysUntilDue: 7,
    ),
    skinProfile: SkinProfile(score: score),
    scalpProfile: ScalpProfile(score: score),
    progressPhotoSession: ProgressPhotoSession(
      localDate: date,
      photos: const <AppearanceProgressPhoto>[],
    ),
    recommendations: const <AppearanceRecommendation>[],
    warnings: const <AppearanceWarning>[],
  );
}

TransformationSnapshot _transformationSnapshot({
  required String date,
  required double score,
}) {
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
    momentumScore: 50,
    readinessScore: score,
    riskLevel: const TransformationRisk(
      level: TransformationRiskLevel.moderate,
      label: 'Moderate',
      message: 'Signals are steady.',
    ),
    nextBestAction: const TransformationNextAction(
      title: 'Maintain',
      description: 'Maintain the plan.',
      source: 'test',
      priority: 1,
    ),
    warnings: const <TransformationSignal>[],
    recommendations: const <TransformationRecommendation>[],
  );
}
