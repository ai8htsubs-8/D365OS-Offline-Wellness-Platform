import 'package:d365_ritual_os/core/appearance/appearance.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/nutrition_log_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/progress_photo_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/exercise/exercise.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/knowledge/repositories/knowledge_repository.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/planning/planning.dart';
import 'package:d365_ritual_os/core/transformation/transformation.dart';
import 'package:d365_ritual_os/core/profile/models/profile_models.dart';
import 'package:d365_ritual_os/core/profile/repositories/user_profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late AppSettingsRepository settingsRepository;
  late RitualTaskRepository taskRepository;
  late AppearanceEngineService appearanceService;
  late PlanningService planningService;
  late HealthEngineService healthService;
  late NutritionEngineService nutritionService;
  late DisciplineEngineService disciplineService;
  late WorkoutSessionRepository workoutRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    final db = database.requireOpenDatabase();
    settingsRepository = AppSettingsRepository(db);
    taskRepository = RitualTaskRepository(db);
    workoutRepository = WorkoutSessionRepository(db);
    planningService = _createPlanningService(
      database: database,
      settingsRepository: settingsRepository,
      taskRepository: taskRepository,
    );
    healthService = _createHealthService(
      database: database,
      taskRepository: taskRepository,
      nutritionLogRepository: NutritionLogRepository(db),
    );
    nutritionService = NutritionEngineService(
      settingsRepository: settingsRepository,
      nutritionRepository: NutritionEngineRepository(
        NutritionLogRepository(db),
      ),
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
    appearanceService = AppearanceEngineService(
      profileRepository: UserProfileRepository(db),
      snapshotRepository: AppearanceSnapshotRepository(db),
      routineLogRepository: AppearanceRoutineLogRepository(db),
      photoRepository: AppearanceProgressPhotoRepository(
        ProgressPhotoRepository(db),
      ),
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

  test(
    'independent appearance toggles remove beard and buzz-cut work',
    () async {
      final profiles = UserProfileRepository(database.requireOpenDatabase());
      await profiles.create(
        UserProfile(
          preferredName: 'Scalp only',
          primaryGoal: PrimaryGoal.generalHealth,
          journeyStartDate: '2026-07-01',
          appearanceModules: const {AppearanceModule.scalp},
        ),
      );
      final tasks = await appearanceService.planningTasksForDate(
        localDate: '2026-07-01',
      );
      expect(
        tasks.where((task) => task.category == AppearanceCategory.beard),
        isEmpty,
      );
      expect(
        tasks.where((task) => task.category == AppearanceCategory.buzzCut),
        isEmpty,
      );
      expect(
        tasks.where((task) => task.category == AppearanceCategory.scalp),
        isNotEmpty,
      );
      final schedule = await appearanceService.calculateBuzzCutSchedule(
        localDate: '2026-07-01',
      );
      expect(schedule.isOverdue, isFalse);
    },
  );

  test('migration v8 keeps appearance routine and snapshot storage', () async {
    final db = database.requireOpenDatabase();

    expect(D365DatabaseSchema.version, 10);
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final tableNames = tables.map((row) => row['name'] as String).toSet();

    expect(tableNames, contains('appearance_routine_logs'));
    expect(tableNames, contains('appearance_snapshots'));

    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    final indexNames = indexes.map((row) => row['name'] as String).toSet();
    expect(indexNames, contains('idx_appearance_routine_logs_date'));
    expect(indexNames, contains('idx_appearance_routine_logs_category_action'));
    expect(indexNames, contains('idx_appearance_snapshots_date'));
    expect(indexNames, contains('idx_appearance_snapshots_score'));
  });

  test(
    'appearance knowledge covers approved categories and bans transplant work',
    () {
      final categories = AppearanceKnowledgeBase.categories;

      expect(
        categories,
        containsAll(<AppearanceCategory>[
          AppearanceCategory.beard,
          AppearanceCategory.buzzCut,
          AppearanceCategory.scalp,
          AppearanceCategory.skin,
          AppearanceCategory.face,
          AppearanceCategory.teeth,
          AppearanceCategory.hands,
          AppearanceCategory.feet,
          AppearanceCategory.fragrance,
          AppearanceCategory.clothing,
          AppearanceCategory.confidence,
        ]),
      );

      final allText = AppearanceKnowledgeBase.routines
          .map((routine) => '${routine.title} ${routine.description}')
          .join(' ')
          .toLowerCase();
      expect(allText, isNot(contains('transplant')));
    },
  );

  test(
    'scores beard, buzz cut, skin, scalp, photos, and overall appearance',
    () async {
      await appearanceService.completeRoutine(
        localDate: '2026-07-06',
        category: AppearanceCategory.beard,
        action: 'trim',
      );
      await appearanceService.completeRoutine(
        localDate: '2026-07-06',
        category: AppearanceCategory.beard,
        action: 'line_up',
      );
      await appearanceService.recordBuzzCut(localDate: '2026-07-06');
      await appearanceService.completeRoutine(
        localDate: '2026-07-06',
        category: AppearanceCategory.skin,
        action: 'face_wash',
      );
      await appearanceService.completeRoutine(
        localDate: '2026-07-06',
        category: AppearanceCategory.skin,
        action: 'sunscreen',
      );
      await appearanceService.completeRoutine(
        localDate: '2026-07-06',
        category: AppearanceCategory.scalp,
        action: 'wash',
      );
      await appearanceService.saveProgressPhoto(
        localDate: '2026-07-06',
        photoType: AppearancePhotoType.front,
        filePath: r'E:\D365OS\photos\front.jpg',
      );

      final snapshot = await appearanceService.generateSnapshot(
        localDate: '2026-07-06',
      );

      expect(snapshot.score.overall, greaterThan(0));
      expect(snapshot.score.beard, greaterThan(0));
      expect(snapshot.score.buzzCut, 100);
      expect(snapshot.score.skinRoutineCompletion, greaterThan(0));
      expect(snapshot.score.scalpRoutineCompletion, greaterThan(0));
      expect(snapshot.score.photoCompliance, greaterThan(0));
      expect(snapshot.buzzCutSchedule.isOverdue, isFalse);
      expect(snapshot.recommendations, isNotEmpty);
      expect(snapshot.warnings, isNotEmpty);
    },
  );

  test('calculates buzz cut schedule and overdue state', () async {
    await appearanceService.recordBuzzCut(localDate: '2026-06-20');

    final schedule = await appearanceService.calculateBuzzCutSchedule(
      localDate: '2026-07-06',
    );

    expect(schedule.lastCutDate, '2026-06-20');
    expect(schedule.recommendedIntervalDays, 14);
    expect(schedule.nextCutDate, '2026-07-04');
    expect(schedule.isOverdue, isTrue);
    expect(schedule.daysOverdue, 2);
  });

  test(
    'prevents duplicate routine entries and validates local photo metadata',
    () async {
      await appearanceService.completeRoutine(
        localDate: '2026-07-06',
        category: AppearanceCategory.beard,
        action: 'trim',
      );

      expect(
        () => appearanceService.completeRoutine(
          localDate: '2026-07-06',
          category: AppearanceCategory.beard,
          action: 'trim',
        ),
        throwsArgumentError,
      );
      expect(
        () => appearanceService.saveProgressPhoto(
          localDate: '2026-07-06',
          photoType: AppearancePhotoType.front,
          filePath: 'https://example.com/front.jpg',
        ),
        throwsArgumentError,
      );
    },
  );

  test('stores, replaces, and deletes progress photo metadata', () async {
    final created = await appearanceService.saveProgressPhoto(
      localDate: '2026-07-06',
      photoType: AppearancePhotoType.left,
      filePath: r'E:\D365OS\photos\left.jpg',
    );
    final updated = await appearanceService.replaceProgressPhoto(
      id: created.id!,
      filePath: r'E:\D365OS\photos\left-replace.jpg',
    );

    expect(updated.filePath, endsWith('left-replace.jpg'));
    final session = await appearanceService.loadProgressPhotoSession(
      localDate: '2026-07-06',
    );
    expect(session.photos.single.photoType, AppearancePhotoType.left);

    await appearanceService.deleteProgressPhoto(created.id!);
    final afterDelete = await appearanceService.loadProgressPhotoSession(
      localDate: '2026-07-06',
    );
    expect(afterDelete.photos, isEmpty);
  });

  test(
    'exposes appearance tasks for Planning without regenerating plans',
    () async {
      final before = await taskRepository.getByDate('2026-07-06');
      final tasks = await appearanceService.planningTasksForDate(
        localDate: '2026-07-06',
      );
      final after = await taskRepository.getByDate('2026-07-06');

      expect(tasks.map((task) => task.title), contains('Beard trim'));
      expect(tasks.map((task) => task.title), contains('Face wash'));
      expect(after.length, before.length);
    },
  );

  test(
    'feeds appearance score, warnings, and recommendations into Transformation',
    () async {
      await appearanceService.recordBuzzCut(localDate: '2026-07-06');
      final transformationService = TransformationEngineService(
        planningService: planningService,
        disciplineEngineService: disciplineService,
        healthEngineService: healthService,
        nutritionEngineService: nutritionService,
        workoutRepository: workoutRepository,
        snapshotRepository: TransformationSnapshotRepository(
          database.requireOpenDatabase(),
        ),
        appearanceEngineService: appearanceService,
      );

      final snapshot = await transformationService.generateTodaySnapshot(
        localDate: '2026-07-06',
      );

      expect(snapshot.appearanceScore, greaterThan(0));
      expect(
        snapshot.recommendations.map((item) => item.title),
        contains('Appearance'),
      );
      expect(
        snapshot.warnings.map((item) => item.source),
        contains('appearance'),
      );
    },
  );
}

PlanningService _createPlanningService({
  required D365Database database,
  required AppSettingsRepository settingsRepository,
  required RitualTaskRepository taskRepository,
}) {
  final db = database.requireOpenDatabase();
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
  required D365Database database,
  required RitualTaskRepository taskRepository,
  required NutritionLogRepository nutritionLogRepository,
}) {
  final db = database.requireOpenDatabase();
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
