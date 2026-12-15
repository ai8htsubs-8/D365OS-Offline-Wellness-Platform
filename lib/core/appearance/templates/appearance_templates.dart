import '../knowledge/appearance_knowledge.dart';
import '../models/appearance_models.dart';

final class AppearanceRoutineTemplates {
  const AppearanceRoutineTemplates._();

  static List<AppearanceTask> tasksForDate(String localDate) {
    return AppearanceKnowledgeBase.routines
        .where((routine) => routine.frequencyDays <= 1)
        .map(
          (routine) => AppearanceTask(
            localDate: localDate,
            title: routine.title,
            category: routine.category,
            action: routine.action,
            description: routine.description,
            frequencyDays: routine.frequencyDays,
          ),
        )
        .toList(growable: false);
  }

  static List<AppearanceTask> coreTasksForDate(String localDate) {
    const core = <String>{
      'beard_trim',
      'skin_face_wash',
      'skin_sunscreen',
      'scalp_wash',
      'scalp_moisturize',
    };
    return AppearanceKnowledgeBase.routines
        .where((routine) => core.contains(routine.identifier))
        .map(
          (routine) => AppearanceTask(
            localDate: localDate,
            title: routine.title,
            category: routine.category,
            action: routine.action,
            description: routine.description,
            frequencyDays: routine.frequencyDays,
          ),
        )
        .toList(growable: false);
  }
}
