import '../../knowledge/models/knowledge_models.dart';
import '../../knowledge/repositories/knowledge_repository.dart';

final class PhaseEngine {
  const PhaseEngine({required this.knowledgeRepository});

  final KnowledgeRepository knowledgeRepository;

  PhaseDefinition activePhaseForDay(int dayNumber) {
    return knowledgeRepository.phaseForDay(dayNumber);
  }

  List<HabitDefinition> priorityHabitsForPhase(PhaseDefinition phase) {
    return phase.priorityHabitIdentifiers
        .map(knowledgeRepository.habitById)
        .toList(growable: false);
  }

  List<String> focusAreasForPhase(PhaseDefinition phase) {
    return <String>[phase.recommendedFocus, ...phase.goals];
  }

  List<RoutineDefinition> recommendedRoutinesForPhase(PhaseDefinition phase) {
    final ids = <String>[
      'morning_routine',
      'office_routine',
      'evening_routine',
    ];
    if (phase.priorityHabitIdentifiers.contains('recovery')) {
      ids.add('recovery_routine');
    }
    if (phase.priorityHabitIdentifiers.any(
      (identifier) =>
          identifier == 'weight_check' || identifier == 'progress_photo',
    )) {
      ids.add('weekend_routine');
    }
    return ids.map(knowledgeRepository.routineById).toList(growable: false);
  }

  List<ScoringDefinition> activeScoringProfile(PhaseDefinition phase) {
    return knowledgeRepository.load().scoring;
  }
}
