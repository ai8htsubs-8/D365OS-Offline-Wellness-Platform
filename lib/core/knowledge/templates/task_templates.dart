import '../models/knowledge_models.dart';

final List<TaskTemplate> taskTemplates = <TaskTemplate>[
  TaskTemplate(
    identifier: 'task_morning_water_base',
    title: 'Morning Water',
    description: 'Drink water shortly after waking.',
    category: KnowledgeCategory.hydration,
    priority: KnowledgePriority.high,
    source: TaskTemplateSource.habit,
    target: 500,
    units: 'ml',
    habitIdentifier: 'morning_water',
  ),
  TaskTemplate(
    identifier: 'task_workout_base',
    title: 'Workout',
    description: 'Complete the planned workout or approved substitute.',
    category: KnowledgeCategory.workout,
    priority: KnowledgePriority.high,
    source: TaskTemplateSource.habit,
    target: 1,
    units: 'session',
    habitIdentifier: 'workout',
  ),
  TaskTemplate(
    identifier: 'task_sleep_base',
    title: 'Sleep Target',
    description: 'Protect the minimum sleep window.',
    category: KnowledgeCategory.sleep,
    priority: KnowledgePriority.high,
    source: TaskTemplateSource.habit,
    target: 420,
    units: 'minutes',
    habitIdentifier: 'sleep_target',
  ),
];
