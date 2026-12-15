import '../models/knowledge_models.dart';

final class TaskTemplateGenerator {
  List<TaskTemplate> generate({
    required Map<String, HabitDefinition> habits,
    RoutineDefinition? routine,
    PhaseDefinition? phase,
    MissionTemplate? mission,
  }) {
    final tasks = <TaskTemplate>[];
    if (routine != null) {
      tasks.addAll(
        _fromHabitIds(
          habitIdentifiers: routine.habitIdentifiers,
          habits: habits,
          source: TaskTemplateSource.routine,
          routineIdentifier: routine.identifier,
        ),
      );
    }
    if (phase != null) {
      tasks.addAll(
        _fromHabitIds(
          habitIdentifiers: phase.priorityHabitIdentifiers,
          habits: habits,
          source: TaskTemplateSource.phase,
          phaseNumber: phase.phaseNumber,
        ),
      );
    }
    if (mission != null) {
      tasks.addAll(
        _fromHabitIds(
          habitIdentifiers: mission.habitIdentifiers,
          habits: habits,
          source: TaskTemplateSource.mission,
          missionIdentifier: mission.identifier,
        ),
      );
    }
    return List<TaskTemplate>.unmodifiable(tasks);
  }

  Iterable<TaskTemplate> _fromHabitIds({
    required Iterable<String> habitIdentifiers,
    required Map<String, HabitDefinition> habits,
    required TaskTemplateSource source,
    String? routineIdentifier,
    String? missionIdentifier,
    int? phaseNumber,
  }) sync* {
    for (final identifier in habitIdentifiers) {
      final habit = habits[identifier];
      if (habit == null || !habit.enabled) {
        continue;
      }
      yield TaskTemplate.fromHabit(
        habit: habit,
        source: source,
        routineIdentifier: routineIdentifier,
        missionIdentifier: missionIdentifier,
        phaseNumber: phaseNumber,
      );
    }
  }
}
