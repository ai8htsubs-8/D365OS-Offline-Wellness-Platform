import '../../database/models/ritual_task_model.dart';
import '../../knowledge/models/knowledge_models.dart';
import '../../knowledge/repositories/knowledge_repository.dart';
import '../models/planning_models.dart';
import '../repositories/planning_repositories.dart';

final class ExecutionPlanService {
  const ExecutionPlanService({
    required this.knowledgeRepository,
    required this.missionRepository,
    required this.routineRepository,
    required this.executionPlanRepository,
  });

  final KnowledgeRepository knowledgeRepository;
  final MissionInstanceRepository missionRepository;
  final RoutineInstanceRepository routineRepository;
  final ExecutionPlanRepository executionPlanRepository;

  Future<ExecutionPlan> persist({
    required JourneyState journeyState,
    required MissionInstance mission,
    required List<RoutineInstance> routines,
    required List<RitualTaskModel> tasks,
    required List<ScoringDefinition> scoringProfile,
    required PlanningRuleResult ruleResult,
  }) async {
    final savedMission = await missionRepository.save(mission);
    final savedRoutines = await routineRepository.saveAll(routines);
    final record = await executionPlanRepository.save(
      ExecutionPlanRecord.create(
        planDate: localDateFromDateTime(journeyState.today),
        missionInstanceId: savedMission.id!,
        phaseNumber: journeyState.currentPhase.phaseNumber,
        journeyDayNumber: journeyState.currentDayNumber,
        taskIds: tasks.map((task) => task.id!).toList(growable: false),
        scoringCategories: scoringProfile
            .map((item) => item.category.name)
            .toList(growable: false),
        recommendationIds: ruleResult.recommendations
            .map((item) => item.identifier)
            .toList(growable: false),
        priorityOrder: ruleResult.priorityOrder,
        warnings: ruleResult.warnings,
        recoverySuggestions: ruleResult.recoverySuggestions,
      ),
    );

    return ExecutionPlan(
      id: record.id,
      planDate: record.planDate,
      mission: savedMission,
      phase: journeyState.currentPhase,
      journeyState: journeyState,
      routines: savedRoutines,
      todaysTasks: tasks,
      scoringProfile: scoringProfile,
      recommendations: ruleResult.recommendations,
      priorityOrder: ruleResult.priorityOrder,
      warnings: ruleResult.warnings,
      recoverySuggestions: ruleResult.recoverySuggestions,
    );
  }
}
