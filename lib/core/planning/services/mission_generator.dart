import '../../knowledge/models/knowledge_models.dart';
import '../../knowledge/repositories/knowledge_repository.dart';
import '../models/planning_models.dart';

final class MissionGenerator {
  const MissionGenerator({required this.knowledgeRepository});

  final KnowledgeRepository knowledgeRepository;

  MissionInstance generate({
    required JourneyState journeyState,
    required double previousCompletionRate,
    required int currentStreak,
  }) {
    final template = _selectTemplate(
      journeyState: journeyState,
      previousCompletionRate: previousCompletionRate,
      currentStreak: currentStreak,
    );
    return MissionInstance.create(
      templateIdentifier: template.identifier,
      title: template.title,
      description: template.description,
      focusArea: template.focus,
      priority: _priorityFor(template),
      recommendedHabits: template.habitIdentifiers,
      generatedDate: journeyState.today,
    );
  }

  MissionTemplate _selectTemplate({
    required JourneyState journeyState,
    required double previousCompletionRate,
    required int currentStreak,
  }) {
    if (journeyState.currentDayNumber > 1 &&
        (previousCompletionRate < 0.5 || currentStreak == 0)) {
      return knowledgeRepository.missionById('reset_day');
    }
    if (journeyState.currentDayNumber % 7 == 0) {
      return knowledgeRepository.missionById('measurement_day');
    }
    if (journeyState.currentPhase.title.contains('Strength')) {
      return knowledgeRepository.missionById('fitness_day');
    }
    return knowledgeRepository.missionById('consistency_day');
  }

  KnowledgePriority _priorityFor(MissionTemplate template) {
    return template.identifier == 'reset_day'
        ? KnowledgePriority.critical
        : KnowledgePriority.high;
  }
}
