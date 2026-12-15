import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/models/ritual_task_model.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/exercise/exercise.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/profile/models/profile_models.dart';
import 'package:d365_ritual_os/core/profile/repositories/user_profile_repository.dart';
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
  late DisciplineEngineService disciplineService;
  late WorkoutSessionRepository workoutRepository;
  late WorkoutEngineService workoutService;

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
    disciplineService = DisciplineEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      taskRepository: taskRepository,
      snapshotRepository: DisciplineSnapshotRepository(db),
    );
    workoutRepository = WorkoutSessionRepository(db);
    workoutService = WorkoutEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      taskRepository: taskRepository,
      workoutRepository: workoutRepository,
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

  test('exercise library contains required definitions and plan templates', () {
    const requiredExercises = <String>{
      'Walking',
      'Jogging',
      'Cycling',
      'Pushups',
      'Squats',
      'Lunges',
      'Plank',
      'Dead Bug',
      'Glute Bridge',
      'Shoulder Press',
      'Bench Press',
      'Incline Press',
      'Chest Fly',
      'Rows',
      'Lat Pulldown',
      'Pullups',
      'Bicep Curl',
      'Hammer Curl',
      'Tricep Pushdown',
      'Overhead Extension',
      'Face Pull',
      'Lateral Raise',
      'Leg Press',
      'Leg Curl',
      'Leg Extension',
      'Calf Raise',
      'Russian Twist',
      'Mountain Climber',
      'Burpees',
      'Stretching',
      'Mobility',
    };
    final exerciseNames = ExerciseLibrary.definitions
        .map((exercise) => exercise.name)
        .toSet();
    final templateNames = WorkoutPlanTemplates.all
        .map((plan) => plan.title)
        .toSet();

    expect(exerciseNames, containsAll(requiredExercises));
    expect(
      ExerciseLibrary.definitions.map((exercise) => exercise.primaryBodyPart),
      containsAll(BodyPart.values),
    );
    expect(
      templateNames,
      containsAll(<String>{
        'Beginner',
        'Fat Loss',
        'Muscle Gain',
        'Maintenance',
        'Recovery',
        'Office Day',
        'Travel Day',
      }),
    );
    expect(
      WorkoutPlanTemplates.byIdentifier('beginner').exerciseGroups,
      isNotEmpty,
    );
  });

  test('migration v4 supports workout plans, sessions, and records', () async {
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final tableNames = tables.map((row) => row['name'] as String).toSet();
    final sessionColumns = await db.rawQuery(
      'PRAGMA table_info(workout_sessions)',
    );
    final exerciseColumns = await db.rawQuery(
      'PRAGMA table_info(workout_exercises)',
    );

    expect(D365DatabaseSchema.version, 10);
    expect(tableNames, contains('workout_plans'));
    expect(D365DatabaseSchema.requiredTables, contains('workout_plans'));
    expect(
      D365DatabaseSchema.requiredIndexes,
      containsAll(<String>{
        'idx_workout_plans_identifier',
        'idx_workout_exercises_session',
      }),
    );
    expect(
      sessionColumns.map((row) => row['name']),
      containsAll(<String>{
        'plan_identifier',
        'title',
        'started_at',
        'finished_at',
        'recovery_status',
        'summary_json',
      }),
    );
    expect(
      exerciseColumns.map((row) => row['name']),
      containsAll(<String>{
        'exercise_identifier',
        'body_part',
        'set_index',
        'completed',
      }),
    );
  });

  test(
    'no-equipment profile receives deterministic equipment-free workout',
    () async {
      final profiles = UserProfileRepository(db);
      await profiles.create(
        UserProfile(
          preferredName: 'No Gear',
          primaryGoal: PrimaryGoal.strength,
          journeyStartDate: '2026-07-01',
          exerciseEnvironment: ExerciseEnvironment.noEquipment,
          equipment: const {ExerciseEquipment.none},
          healthModules: const {HealthModule.workouts},
        ),
      );
      workoutService = WorkoutEngineService(
        planningService: planningService,
        healthEngineService: healthService,
        taskRepository: taskRepository,
        workoutRepository: workoutRepository,
        profileRepository: profiles,
      );
      final plan = await workoutService.generateTodaysWorkout(
        today: DateTime.utc(2026, 7, 1),
      );
      expect(plan.totalExercises, greaterThan(0));
      final ids = plan.exerciseGroups
          .expand((group) => group.sets)
          .map((set) => set.exercise.identifier)
          .toList();
      expect(
        ids,
        everyElement(
          isIn(<String>{
            'walking',
            'jogging',
            'pushups',
            'squats',
            'lunges',
            'plank',
            'dead_bug',
            'glute_bridge',
            'russian_twist',
            'mountain_climber',
            'burpees',
            'stretching',
            'mobility',
          }),
        ),
      );
      expect(ids.toSet().length, ids.length);
    },
  );

  test(
    'generates today workout and registers it as a planning routine',
    () async {
      final plan = await workoutService.generateTodaysWorkout(
        today: DateTime.utc(2026, 7, 6, 9),
      );
      final tasks = await taskRepository.getByDate('2026-07-06');

      expect(plan.identifier, 'beginner');
      expect(plan.exerciseGroups, isNotEmpty);
      expect(plan.estimatedDurationMinutes, greaterThan(0));
      expect(
        plan.exerciseGroups.expand((group) => group.sets),
        contains(
          isA<ExerciseSet>().having(
            (set) => set.exercise.name,
            'exercise name',
            'Walking',
          ),
        ),
      );
      expect(
        tasks,
        contains(
          isA<RitualTaskModel>()
              .having((task) => task.category, 'category', TaskCategory.fitness)
              .having((task) => task.title, 'title', 'Workout: Beginner'),
        ),
      );
    },
  );

  test(
    'creates, starts, finishes, and persists workout session records',
    () async {
      final plan = WorkoutPlanTemplates.byIdentifier('beginner');
      final created = await workoutService.createSession(
        plan: plan,
        scheduledDate: '2026-07-06',
      );
      final started = await workoutService.startSession(
        sessionId: created.id!,
        startedAt: DateTime.utc(2026, 7, 6, 7),
      );
      final finished = await workoutService.finishSession(
        sessionId: started.id!,
        finishedAt: DateTime.utc(2026, 7, 6, 7, 35),
      );
      final loaded = await workoutRepository.getSession(finished.id!);

      expect(created.status, WorkoutSessionStatus.planned);
      expect(started.status, WorkoutSessionStatus.active);
      expect(finished.status, WorkoutSessionStatus.completed);
      expect(finished.summary.durationMinutes, 35);
      expect(finished.summary.estimatedCalories, greaterThan(0));
      expect(finished.records, isNotEmpty);
      expect(loaded!.records.map((record) => record.exercise.name), isNotEmpty);
      expect(
        await workoutRepository.getSessionsByDate('2026-07-06'),
        hasLength(1),
      );
    },
  );

  test(
    'completion updates health movement and discipline-affecting tasks',
    () async {
      await taskRepository.create(
        RitualTaskModel.create(
          taskDate: '2026-07-06',
          category: TaskCategory.fitness,
          title: 'Workout: Beginner',
          targetValue: 1,
          targetUnit: 'session',
        ),
      );
      await taskRepository.create(
        RitualTaskModel.create(
          taskDate: '2026-07-06',
          category: TaskCategory.movement,
          title: 'Complete movement',
          targetValue: 8000,
          targetUnit: 'steps',
        ),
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

      final health = await healthService.loadSummary(localDate: '2026-07-06');
      final tasks = await taskRepository.getByDate('2026-07-06');
      final discipline = await disciplineService.loadTodaySnapshot(
        today: DateTime.utc(2026, 7, 6, 8),
      );

      expect(health.caloriesBurned, greaterThan(0));
      expect(health.steps, greaterThan(0));
      expect(
        tasks.where((task) => task.status == TaskStatus.completed),
        hasLength(2),
      );
      expect(discipline.movementScore, greaterThan(0));
      expect(discipline.completionScore, greaterThan(0));
    },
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
