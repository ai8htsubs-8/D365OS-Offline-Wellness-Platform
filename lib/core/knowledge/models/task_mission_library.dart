part of 'knowledge_models.dart';

final class TaskTemplate {
  TaskTemplate({
    required this.identifier,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.source,
    this.target,
    this.units,
    this.habitIdentifier,
    this.routineIdentifier,
    this.missionIdentifier,
    this.phaseNumber,
  });

  final String identifier;
  final String title;
  final String description;
  final KnowledgeCategory category;
  final KnowledgePriority priority;
  final TaskTemplateSource source;
  final double? target;
  final String? units;
  final String? habitIdentifier;
  final String? routineIdentifier;
  final String? missionIdentifier;
  final int? phaseNumber;

  TaskTemplate copyWith({
    String? identifier,
    String? title,
    String? description,
    KnowledgeCategory? category,
    KnowledgePriority? priority,
    TaskTemplateSource? source,
    double? target,
    String? units,
    String? habitIdentifier,
    String? routineIdentifier,
    String? missionIdentifier,
    int? phaseNumber,
  }) {
    return TaskTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      source: source ?? this.source,
      target: target ?? this.target,
      units: units ?? this.units,
      habitIdentifier: habitIdentifier ?? this.habitIdentifier,
      routineIdentifier: routineIdentifier ?? this.routineIdentifier,
      missionIdentifier: missionIdentifier ?? this.missionIdentifier,
      phaseNumber: phaseNumber ?? this.phaseNumber,
    );
  }

  factory TaskTemplate.fromHabit({
    required HabitDefinition habit,
    required TaskTemplateSource source,
    String? routineIdentifier,
    String? missionIdentifier,
    int? phaseNumber,
  }) {
    final context =
        routineIdentifier ??
        missionIdentifier ??
        phaseNumber?.toString() ??
        'base';
    return TaskTemplate(
      identifier: '${source.name}_${context}_${habit.identifier}',
      title: habit.title,
      description: habit.description,
      category: habit.category,
      priority: habit.priority,
      source: source,
      target: habit.defaultTarget,
      units: habit.units,
      habitIdentifier: habit.identifier,
      routineIdentifier: routineIdentifier,
      missionIdentifier: missionIdentifier,
      phaseNumber: phaseNumber,
    );
  }

  factory TaskTemplate.fromMap(Map<String, Object?> map) {
    return TaskTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      category: _enumValue(
        KnowledgeCategory.values,
        map['category'],
        KnowledgeCategory.discipline,
      ),
      priority: _enumValue(
        KnowledgePriority.values,
        map['priority'],
        KnowledgePriority.normal,
      ),
      source: _enumValue(
        TaskTemplateSource.values,
        map['source'],
        TaskTemplateSource.habit,
      ),
      target: (map['target'] as num?)?.toDouble(),
      units: map['units'] as String?,
      habitIdentifier: map['habitIdentifier'] as String?,
      routineIdentifier: map['routineIdentifier'] as String?,
      missionIdentifier: map['missionIdentifier'] as String?,
      phaseNumber: map['phaseNumber'] as int?,
    );
  }

  factory TaskTemplate.fromJson(Map<String, Object?> json) =>
      TaskTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'category': category.name,
    'priority': priority.name,
    'source': source.name,
    'target': target,
    'units': units,
    'habitIdentifier': habitIdentifier,
    'routineIdentifier': routineIdentifier,
    'missionIdentifier': missionIdentifier,
    'phaseNumber': phaseNumber,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'task_missing_identifier',
    titleCode: 'task_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is TaskTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class MissionTemplate {
  MissionTemplate({
    required this.identifier,
    required this.title,
    required this.description,
    required List<String> habitIdentifiers,
    required this.focus,
  }) : habitIdentifiers = List.unmodifiable(habitIdentifiers);

  final String identifier;
  final String title;
  final String description;
  final List<String> habitIdentifiers;
  final String focus;

  MissionTemplate copyWith({
    String? identifier,
    String? title,
    String? description,
    List<String>? habitIdentifiers,
    String? focus,
  }) {
    return MissionTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      habitIdentifiers: habitIdentifiers ?? this.habitIdentifiers,
      focus: focus ?? this.focus,
    );
  }

  factory MissionTemplate.fromMap(Map<String, Object?> map) {
    return MissionTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      habitIdentifiers: _stringList(map['habitIdentifiers']),
      focus: map['focus']! as String,
    );
  }

  factory MissionTemplate.fromJson(Map<String, Object?> json) =>
      MissionTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'habitIdentifiers': habitIdentifiers,
    'focus': focus,
  };

  KnowledgeValidationResult validate() {
    final issues = <KnowledgeValidationIssue>[];
    _required(
      identifier,
      'mission_missing_identifier',
      'Mission identifier',
      issues,
    );
    _required(title, 'mission_missing_title', 'Mission title', issues);
    if (habitIdentifiers.isEmpty) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'mission_missing_habits',
          message: 'Mission must reference at least one habit.',
        ),
      );
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  @override
  bool operator ==(Object other) =>
      other is MissionTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class KnowledgeLibrary {
  KnowledgeLibrary({
    required List<PhaseDefinition> phases,
    required List<HabitDefinition> habits,
    required List<RoutineDefinition> routines,
    required List<MissionTemplate> missions,
    required List<RuleTemplate> rules,
    required List<TaskTemplate> taskTemplates,
    required List<RecommendationTemplate> recommendations,
    required List<ScoringDefinition> scoring,
    required List<WorkoutTemplate> workouts,
    required List<MealTemplate> meals,
    required List<HydrationTemplate> hydration,
    required List<SleepTemplate> sleep,
    required List<SmokingTemplate> smoking,
    required List<GroomingTemplate> grooming,
    required List<ScalpCareTemplate> scalpCare,
    required List<AchievementDefinition> achievements,
  }) : phases = List.unmodifiable(phases),
       habits = List.unmodifiable(habits),
       routines = List.unmodifiable(routines),
       missions = List.unmodifiable(missions),
       rules = List.unmodifiable(rules),
       taskTemplates = List.unmodifiable(taskTemplates),
       recommendations = List.unmodifiable(recommendations),
       scoring = List.unmodifiable(scoring),
       workouts = List.unmodifiable(workouts),
       meals = List.unmodifiable(meals),
       hydration = List.unmodifiable(hydration),
       sleep = List.unmodifiable(sleep),
       smoking = List.unmodifiable(smoking),
       grooming = List.unmodifiable(grooming),
       scalpCare = List.unmodifiable(scalpCare),
       achievements = List.unmodifiable(achievements);

  final List<PhaseDefinition> phases;
  final List<HabitDefinition> habits;
  final List<RoutineDefinition> routines;
  final List<MissionTemplate> missions;
  final List<RuleTemplate> rules;
  final List<TaskTemplate> taskTemplates;
  final List<RecommendationTemplate> recommendations;
  final List<ScoringDefinition> scoring;
  final List<WorkoutTemplate> workouts;
  final List<MealTemplate> meals;
  final List<HydrationTemplate> hydration;
  final List<SleepTemplate> sleep;
  final List<SmokingTemplate> smoking;
  final List<GroomingTemplate> grooming;
  final List<ScalpCareTemplate> scalpCare;
  final List<AchievementDefinition> achievements;

  Map<String, HabitDefinition> get habitsById => <String, HabitDefinition>{
    for (final habit in habits) habit.identifier: habit,
  };

  KnowledgeLibrary copyWith({
    List<PhaseDefinition>? phases,
    List<HabitDefinition>? habits,
    List<RoutineDefinition>? routines,
    List<MissionTemplate>? missions,
    List<RuleTemplate>? rules,
    List<TaskTemplate>? taskTemplates,
    List<RecommendationTemplate>? recommendations,
    List<ScoringDefinition>? scoring,
    List<WorkoutTemplate>? workouts,
    List<MealTemplate>? meals,
    List<HydrationTemplate>? hydration,
    List<SleepTemplate>? sleep,
    List<SmokingTemplate>? smoking,
    List<GroomingTemplate>? grooming,
    List<ScalpCareTemplate>? scalpCare,
    List<AchievementDefinition>? achievements,
  }) {
    return KnowledgeLibrary(
      phases: phases ?? this.phases,
      habits: habits ?? this.habits,
      routines: routines ?? this.routines,
      missions: missions ?? this.missions,
      rules: rules ?? this.rules,
      taskTemplates: taskTemplates ?? this.taskTemplates,
      recommendations: recommendations ?? this.recommendations,
      scoring: scoring ?? this.scoring,
      workouts: workouts ?? this.workouts,
      meals: meals ?? this.meals,
      hydration: hydration ?? this.hydration,
      sleep: sleep ?? this.sleep,
      smoking: smoking ?? this.smoking,
      grooming: grooming ?? this.grooming,
      scalpCare: scalpCare ?? this.scalpCare,
      achievements: achievements ?? this.achievements,
    );
  }
}
