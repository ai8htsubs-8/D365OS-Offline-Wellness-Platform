import '../../database/models/ritual_task_model.dart';
import '../../database/enums/database_enums.dart';
import '../../database/repositories/ritual_task_repository.dart';
import '../../knowledge/generator/task_template_generator.dart';
import '../../knowledge/models/knowledge_models.dart';
import '../../knowledge/repositories/knowledge_repository.dart';
import '../models/planning_models.dart';
import '../../profile/models/profile_models.dart';

final class TaskGenerator {
  TaskGenerator({
    required this.knowledgeRepository,
    required this.taskRepository,
    TaskTemplateGenerator? templateGenerator,
  }) : templateGenerator = templateGenerator ?? TaskTemplateGenerator();

  final KnowledgeRepository knowledgeRepository;
  final RitualTaskRepository taskRepository;
  final TaskTemplateGenerator templateGenerator;

  Future<List<RitualTaskModel>> generateForDate({
    required String localDate,
    required List<RoutineInstance> routines,
    required PhaseDefinition phase,
    required MissionInstance mission,
    PersonalizationContext? personalization,
  }) async {
    final existing = await taskRepository.getByDate(localDate);
    if (existing.isNotEmpty) {
      await _reconcileDisabledPendingTasks(existing, personalization);
      return taskRepository.getByDate(localDate);
    }

    final templatesByHabit = <String, TaskTemplate>{};
    for (final routine in routines) {
      final routineDefinition = knowledgeRepository.routineById(
        routine.identifier,
      );
      for (final template in templateGenerator.generate(
        habits: knowledgeRepository.habitsById,
        routine: routineDefinition,
      )) {
        final habitIdentifier = template.habitIdentifier;
        if (habitIdentifier != null &&
            _enabled(template.category, personalization) &&
            _allowsWork(template, personalization)) {
          templatesByHabit.putIfAbsent(habitIdentifier, () => template);
        }
      }
    }
    final missionTemplate = knowledgeRepository.missionById(
      mission.templateIdentifier,
    );
    for (final template in templateGenerator.generate(
      habits: knowledgeRepository.habitsById,
      phase: phase,
      mission: missionTemplate,
    )) {
      final habitIdentifier = template.habitIdentifier;
      if (habitIdentifier != null &&
          _enabled(template.category, personalization) &&
          _allowsWork(template, personalization)) {
        templatesByHabit.putIfAbsent(habitIdentifier, () => template);
      }
    }

    final orderedTemplates = templatesByHabit.values.toList(growable: false)
      ..sort((left, right) {
        final priority = right.priority.index.compareTo(left.priority.index);
        return priority == 0 ? left.title.compareTo(right.title) : priority;
      });

    final created = <RitualTaskModel>[];
    for (final template in orderedTemplates) {
      created.add(
        await taskRepository.create(
          RitualTaskModel.create(
            taskDate: localDate,
            category: taskCategoryFor(template.category),
            title: template.title,
            description: template.description,
            targetValue: template.target,
            targetUnit: template.units,
            priority: taskPriorityFor(template.priority),
            notes: 'knowledge:${template.identifier}',
          ),
        ),
      );
    }
    return List<RitualTaskModel>.unmodifiable(created);
  }

  Future<void> _reconcileDisabledPendingTasks(
    List<RitualTaskModel> tasks,
    PersonalizationContext? context,
  ) async {
    if (context == null) return;
    for (final task in tasks) {
      if (task.status != TaskStatus.pending ||
          !(task.notes?.startsWith('knowledge:') ?? false) ||
          _enabledTask(task, context)) {
        continue;
      }
      final id = task.id;
      if (id != null) {
        await taskRepository.softDelete(id);
      }
    }
  }

  bool _enabledTask(RitualTaskModel task, PersonalizationContext context) {
    final category = task.category.name;
    final moduleEnabled = switch (category) {
      'smoking' => context.isHealthEnabled(HealthModule.smoking),
      'nutrition' => context.isHealthEnabled(HealthModule.nutrition),
      'water' => context.isHealthEnabled(HealthModule.hydration),
      'sleep' => context.isHealthEnabled(HealthModule.sleep),
      'fitness' => context.isHealthEnabled(HealthModule.workouts),
      'movement' => context.isHealthEnabled(HealthModule.steps),
      'recovery' => context.isHealthEnabled(HealthModule.recovery),
      'measurement' => context.isHealthEnabled(HealthModule.measurements),
      'photo' => context.isAppearanceEnabled(AppearanceModule.progressPhotos),
      'grooming' => context.enabledAppearanceModules.isNotEmpty,
      'scalp' => context.isAppearanceEnabled(AppearanceModule.scalp),
      _ => true,
    };
    return moduleEnabled &&
        context.allowsAppearanceWork('${task.title} ${task.description ?? ''}');
  }

  bool _allowsWork(TaskTemplate template, PersonalizationContext? context) {
    if (context == null) return true;
    return context.allowsAppearanceWork(
      '${template.identifier} ${template.title} ${template.description}',
    );
  }

  bool _enabled(KnowledgeCategory category, PersonalizationContext? context) {
    if (context == null) return true;
    return switch (category.name) {
      'smoking' => context.isHealthEnabled(HealthModule.smoking),
      'nutrition' => context.isHealthEnabled(HealthModule.nutrition),
      'water' || 'hydration' => context.isHealthEnabled(HealthModule.hydration),
      'sleep' => context.isHealthEnabled(HealthModule.sleep),
      'fitness' => context.isHealthEnabled(HealthModule.workouts),
      'movement' => context.isHealthEnabled(HealthModule.steps),
      'recovery' => context.isHealthEnabled(HealthModule.recovery),
      'measurement' => context.isHealthEnabled(HealthModule.measurements),
      'photo' => context.isAppearanceEnabled(AppearanceModule.progressPhotos),
      'grooming' =>
        context.isAppearanceEnabled(AppearanceModule.beard) ||
            context.isAppearanceEnabled(AppearanceModule.buzzCut) ||
            context.isAppearanceEnabled(AppearanceModule.skin),
      'scalp' => context.isAppearanceEnabled(AppearanceModule.scalp),
      _ => true,
    };
  }
}
