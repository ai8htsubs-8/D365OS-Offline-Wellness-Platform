import '../../database/enums/database_enums.dart';
import '../../database/models/ritual_task_model.dart';
import '../../knowledge/models/knowledge_models.dart';
import '../../knowledge/repositories/knowledge_repository.dart';
import '../models/planning_models.dart';

final class PlanningRuleEngine {
  const PlanningRuleEngine({required this.knowledgeRepository});

  final KnowledgeRepository knowledgeRepository;

  PlanningRuleResult evaluate({
    required JourneyState journeyState,
    required MissionInstance mission,
    required List<RitualTaskModel> tasks,
  }) {
    final recommendations = <RecommendationTemplate>{};
    final warnings = <String>[];
    final recoverySuggestions = <String>[];

    if (tasks.isEmpty) {
      warnings.add('No generated tasks are available for today.');
    }
    if (tasks.any((task) => task.category == TaskCategory.water)) {
      recommendations.add(
        knowledgeRepository.recommendationById('hydration_reminder'),
      );
    }
    if (tasks.any((task) => task.category == TaskCategory.fitness)) {
      recommendations.add(
        knowledgeRepository.recommendationById('workout_reminder'),
      );
    }
    if (tasks.any((task) => task.category == TaskCategory.sleep)) {
      recommendations.add(
        knowledgeRepository.recommendationById('sleep_advice'),
      );
    }
    if (mission.focusArea == 'Reset' ||
        tasks.any((task) => task.category == TaskCategory.recovery)) {
      recommendations.add(
        knowledgeRepository.recommendationById('recovery_advice'),
      );
      recoverySuggestions.add(
        'Use the recovery routine if energy or sleep is low.',
      );
    }
    if (tasks.any((task) => task.category == TaskCategory.smoking)) {
      recommendations.add(
        knowledgeRepository.recommendationById(
          'smoking_reduction_encouragement',
        ),
      );
    }

    final priorityOrder = tasks
        .map((task) => task.title)
        .toList(growable: false);

    return PlanningRuleResult(
      recommendations: List<RecommendationTemplate>.unmodifiable(
        recommendations,
      ),
      warnings: List<String>.unmodifiable(warnings),
      priorityOrder: priorityOrder,
      recoverySuggestions: List<String>.unmodifiable(recoverySuggestions),
    );
  }
}
