import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:d365_ritual_os/core/knowledge/repositories/knowledge_repository.dart';
import 'package:d365_ritual_os/core/planning/models/planning_models.dart';
import 'package:d365_ritual_os/core/planning/repositories/planning_repositories.dart';
import 'package:d365_ritual_os/core/planning/services/daily_planning_coordinator.dart';
import 'package:d365_ritual_os/core/planning/services/execution_plan_service.dart';
import 'package:d365_ritual_os/core/planning/services/journey_state_service.dart';
import 'package:d365_ritual_os/core/planning/services/mission_generator.dart';
import 'package:d365_ritual_os/core/planning/services/phase_engine.dart';
import 'package:d365_ritual_os/core/planning/services/planning_rule_engine.dart';
import 'package:d365_ritual_os/core/planning/services/routine_generator.dart';
import 'package:d365_ritual_os/core/planning/services/task_generator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late DefaultKnowledgeRepository knowledgeRepository;
  late AppSettingsRepository settingsRepository;
  late MissionInstanceRepository missionRepository;
  late RoutineInstanceRepository routineRepository;
  late ExecutionPlanRepository executionPlanRepository;
  late RitualTaskRepository ritualTaskRepository;
  late DailyPlanningCoordinator Function() createCoordinator;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    final db = database.requireOpenDatabase();
    knowledgeRepository = DefaultKnowledgeRepository();
    settingsRepository = AppSettingsRepository(db);
    missionRepository = MissionInstanceRepository(db);
    routineRepository = RoutineInstanceRepository(db);
    executionPlanRepository = ExecutionPlanRepository(db);
    ritualTaskRepository = RitualTaskRepository(db);
    createCoordinator = () => DailyPlanningCoordinator(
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
        taskRepository: ritualTaskRepository,
      ),
      ruleEngine: PlanningRuleEngine(knowledgeRepository: knowledgeRepository),
      executionPlanService: ExecutionPlanService(
        knowledgeRepository: knowledgeRepository,
        missionRepository: missionRepository,
        routineRepository: routineRepository,
        executionPlanRepository: executionPlanRepository,
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'current migrations include planning persistence tables and indexes',
    () async {
      final db = database.requireOpenDatabase();
      final rows = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      );
      final tableNames = rows.map((row) => row['name'] as String).toSet();

      expect(await db.getVersion(), D365DatabaseSchema.version);
      expect(D365DatabaseSchema.version, 10);
      expect(
        tableNames,
        containsAll(<String>{
          'mission_instances',
          'routine_instances',
          'execution_plans',
        }),
      );
    },
  );

  test(
    'journey state calculates day, phase, remaining days, and progress',
    () async {
      await settingsRepository.setValue('journey_start_date', '2026-01-01');
      final service = JourneyStateService(
        settingsRepository: settingsRepository,
        knowledgeRepository: knowledgeRepository,
      );

      final state = await service.load(today: DateTime.utc(2026, 1, 8));

      expect(state.currentDayNumber, 8);
      expect(state.currentPhase.title, 'Foundation Reset');
      expect(state.daysCompleted, 7);
      expect(state.daysRemaining, 357);
      expect(state.journeyStatus, JourneyStatus.active);
      expect(state.phaseProgress, closeTo(8 / 30, 0.001));
      expect(state.overallProgress, closeTo(8 / 365, 0.001));
    },
  );

  test(
    'phase engine returns active phase priorities, focus, routines, and scoring',
    () {
      final engine = PhaseEngine(knowledgeRepository: knowledgeRepository);

      final phase = engine.activePhaseForDay(91);
      final priorities = engine.priorityHabitsForPhase(phase);

      expect(phase.title, 'Strength & Fat Loss');
      expect(priorities.map((habit) => habit.identifier), contains('workout'));
      expect(
        engine
            .recommendedRoutinesForPhase(phase)
            .map((item) => item.identifier),
        contains('morning_routine'),
      );
      expect(
        engine.activeScoringProfile(phase).map((item) => item.identifier),
        contains('score_overall'),
      );
    },
  );

  test(
    'mission and routine generation are deterministic from journey and phase state',
    () async {
      await settingsRepository.setValue('journey_start_date', '2026-01-01');
      final journey = await JourneyStateService(
        settingsRepository: settingsRepository,
        knowledgeRepository: knowledgeRepository,
      ).load(today: DateTime.utc(2026, 1, 4));
      final mission = MissionGenerator(knowledgeRepository: knowledgeRepository)
          .generate(
            journeyState: journey,
            previousCompletionRate: 0.9,
            currentStreak: 3,
          );
      final routines =
          RoutineGenerator(knowledgeRepository: knowledgeRepository).generate(
            mission: mission,
            phase: journey.currentPhase,
            generatedDate: DateTime.utc(2026, 1, 4),
          );

      expect(mission.title, 'Consistency Day');
      expect(mission.focusArea, 'Consistency');
      expect(mission.recommendedHabits, contains('morning_water'));
      expect(
        routines.map((routine) => routine.identifier),
        containsAll(<String>{
          'morning_routine',
          'office_routine',
          'evening_routine',
          'weekend_routine',
        }),
      );
    },
  );

  test(
    'task generator persists executable tasks once and reuses existing daily tasks',
    () async {
      final phase = knowledgeRepository.phaseForDay(1);
      final mission = MissionGenerator(knowledgeRepository: knowledgeRepository)
          .generate(
            journeyState: JourneyState(
              journeyStartDate: DateTime.utc(2026, 1, 1),
              today: DateTime.utc(2026, 1, 1),
              currentDayNumber: 1,
              currentPhase: phase,
              daysCompleted: 0,
              daysRemaining: 364,
              phaseProgress: 1 / 30,
              overallProgress: 1 / 365,
              journeyStatus: JourneyStatus.active,
            ),
            previousCompletionRate: 1,
            currentStreak: 0,
          );
      final routines =
          RoutineGenerator(knowledgeRepository: knowledgeRepository).generate(
            mission: mission,
            phase: phase,
            generatedDate: DateTime.utc(2026, 1, 1),
          );
      final generator = TaskGenerator(
        knowledgeRepository: knowledgeRepository,
        taskRepository: ritualTaskRepository,
      );

      final first = await generator.generateForDate(
        localDate: '2026-01-01',
        routines: routines,
        phase: phase,
        mission: mission,
      );
      final second = await generator.generateForDate(
        localDate: '2026-01-01',
        routines: routines,
        phase: phase,
        mission: mission,
      );

      expect(first, isNotEmpty);
      expect(second.map((task) => task.id), first.map((task) => task.id));
      expect(
        await ritualTaskRepository.getByDate('2026-01-01'),
        hasLength(first.length),
      );
    },
  );

  test(
    'execution plan service persists plan, mission, routines, recommendations, and warnings',
    () async {
      await settingsRepository.setValue('journey_start_date', '2026-01-01');
      final coordinator = createCoordinator();

      final plan = await coordinator.ensurePlan(
        today: DateTime.utc(2026, 1, 1),
      );

      expect(plan.mission.title, isNotEmpty);
      expect(plan.phase.title, 'Foundation Reset');
      expect(plan.todaysTasks, isNotEmpty);
      expect(
        plan.scoringProfile.map((item) => item.identifier),
        contains('score_overall'),
      );
      expect(
        plan.recommendations.map((item) => item.identifier),
        contains('hydration_reminder'),
      );
      expect(plan.priorityOrder.first, isNotEmpty);
      expect(await missionRepository.getByDate('2026-01-01'), isNotNull);
      expect(await routineRepository.getByDate('2026-01-01'), isNotEmpty);
      expect(await executionPlanRepository.getByDate('2026-01-01'), isNotNull);
    },
  );

  test(
    'planning coordinator is deterministic and prevents duplicate plans and tasks',
    () async {
      await settingsRepository.setValue('journey_start_date', '2026-01-01');
      final coordinator = createCoordinator();

      final first = await coordinator.ensurePlan(
        today: DateTime.utc(2026, 1, 2),
      );
      final second = await coordinator.ensurePlan(
        today: DateTime.utc(2026, 1, 2),
      );

      expect(second.id, first.id);
      expect(
        second.todaysTasks.map((task) => task.id),
        first.todaysTasks.map((task) => task.id),
      );
      expect(
        await routineRepository.getByDate('2026-01-02'),
        hasLength(first.routines.length),
      );
    },
  );
}
