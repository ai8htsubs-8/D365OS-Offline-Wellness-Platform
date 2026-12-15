import '../models/planning_models.dart';
import 'execution_plan_service.dart';
import 'journey_state_service.dart';
import 'mission_generator.dart';
import 'phase_engine.dart';
import 'planning_rule_engine.dart';
import 'routine_generator.dart';
import 'task_generator.dart';
import '../../profile/models/profile_models.dart';
import '../../profile/repositories/user_profile_repository.dart';

final class DailyPlanningCoordinator {
  const DailyPlanningCoordinator({
    required this.journeyStateService,
    required this.phaseEngine,
    required this.missionGenerator,
    required this.routineGenerator,
    required this.taskGenerator,
    required this.ruleEngine,
    required this.executionPlanService,
    this.profileRepository,
  });

  final JourneyStateService journeyStateService;
  final PhaseEngine phaseEngine;
  final MissionGenerator missionGenerator;
  final RoutineGenerator routineGenerator;
  final TaskGenerator taskGenerator;
  final PlanningRuleEngine ruleEngine;
  final ExecutionPlanService executionPlanService;
  final UserProfileRepository? profileRepository;

  Future<ExecutionPlan> ensurePlan({DateTime? today}) async {
    final journeyState = await journeyStateService.load(today: today);
    final profile = await profileRepository?.getActive();
    final personalization = profile == null
        ? null
        : PersonalizationContext(profile: profile);
    final phase = phaseEngine.activePhaseForDay(journeyState.currentDayNumber);
    final mission = missionGenerator.generate(
      journeyState: journeyState,
      previousCompletionRate: journeyState.daysCompleted == 0 ? 1 : 0.9,
      currentStreak: journeyState.daysCompleted,
    );
    final routines = routineGenerator.generate(
      mission: mission,
      phase: phase,
      generatedDate: journeyState.today,
    );
    final tasks = await taskGenerator.generateForDate(
      localDate: localDateFromDateTime(journeyState.today),
      routines: routines,
      phase: phase,
      mission: mission,
      personalization: personalization,
    );
    final ruleResult = ruleEngine.evaluate(
      journeyState: journeyState,
      mission: mission,
      tasks: tasks,
    );
    return executionPlanService.persist(
      journeyState: journeyState,
      mission: mission,
      routines: routines,
      tasks: tasks,
      scoringProfile: phaseEngine.activeScoringProfile(phase),
      ruleResult: ruleResult,
    );
  }
}
