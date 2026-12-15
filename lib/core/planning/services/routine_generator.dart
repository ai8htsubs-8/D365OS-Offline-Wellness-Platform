import '../../knowledge/models/knowledge_models.dart';
import '../../knowledge/repositories/knowledge_repository.dart';
import '../models/planning_models.dart';

final class RoutineGenerator {
  const RoutineGenerator({required this.knowledgeRepository});

  final KnowledgeRepository knowledgeRepository;

  List<RoutineInstance> generate({
    required MissionInstance mission,
    required PhaseDefinition phase,
    required DateTime generatedDate,
  }) {
    final ids = <String>[
      'morning_routine',
      'office_routine',
      'evening_routine',
    ];
    if (mission.focusArea == 'Recovery' || mission.focusArea == 'Reset') {
      ids.add('recovery_routine');
    }
    if (generatedDate.weekday == DateTime.sunday ||
        mission.focusArea == 'Measurement') {
      ids.add('weekend_routine');
    }
    return ids
        .map(knowledgeRepository.routineById)
        .map(
          (definition) => RoutineInstance.fromDefinition(
            definition: definition,
            generatedDate: generatedDate,
          ),
        )
        .toList(growable: false);
  }
}
