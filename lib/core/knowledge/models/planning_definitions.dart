part of 'knowledge_models.dart';

final class RoutineDefinition {
  RoutineDefinition({
    required this.identifier,
    required this.title,
    required this.description,
    required List<String> habitIdentifiers,
    this.recommendedWindow,
  }) : habitIdentifiers = List.unmodifiable(habitIdentifiers);

  final String identifier;
  final String title;
  final String description;
  final List<String> habitIdentifiers;
  final String? recommendedWindow;

  RoutineDefinition copyWith({
    String? identifier,
    String? title,
    String? description,
    List<String>? habitIdentifiers,
    String? recommendedWindow,
  }) {
    return RoutineDefinition(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      habitIdentifiers: habitIdentifiers ?? this.habitIdentifiers,
      recommendedWindow: recommendedWindow ?? this.recommendedWindow,
    );
  }

  factory RoutineDefinition.fromMap(Map<String, Object?> map) {
    return RoutineDefinition(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      habitIdentifiers: _stringList(map['habitIdentifiers']),
      recommendedWindow: map['recommendedWindow'] as String?,
    );
  }

  factory RoutineDefinition.fromJson(Map<String, Object?> json) =>
      RoutineDefinition.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'habitIdentifiers': habitIdentifiers,
    'recommendedWindow': recommendedWindow,
  };

  KnowledgeValidationResult validate() {
    final issues = <KnowledgeValidationIssue>[];
    _required(
      identifier,
      'routine_missing_identifier',
      'Routine identifier',
      issues,
    );
    _required(title, 'routine_missing_title', 'Routine title', issues);
    if (habitIdentifiers.isEmpty) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'routine_missing_habits',
          message: 'Routine must reference at least one habit.',
        ),
      );
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  @override
  bool operator ==(Object other) =>
      other is RoutineDefinition && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class RuleTemplate {
  RuleTemplate({
    required this.identifier,
    required this.title,
    required this.description,
    required this.trigger,
    required this.conditionKey,
    required List<String> recommendationIdentifiers,
    required this.enabled,
  }) : recommendationIdentifiers = List.unmodifiable(recommendationIdentifiers);

  final String identifier;
  final String title;
  final String description;
  final RuleTrigger trigger;
  final String conditionKey;
  final List<String> recommendationIdentifiers;
  final bool enabled;

  RuleTemplate copyWith({
    String? identifier,
    String? title,
    String? description,
    RuleTrigger? trigger,
    String? conditionKey,
    List<String>? recommendationIdentifiers,
    bool? enabled,
  }) {
    return RuleTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      trigger: trigger ?? this.trigger,
      conditionKey: conditionKey ?? this.conditionKey,
      recommendationIdentifiers:
          recommendationIdentifiers ?? this.recommendationIdentifiers,
      enabled: enabled ?? this.enabled,
    );
  }

  factory RuleTemplate.fromMap(Map<String, Object?> map) {
    return RuleTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      trigger: _enumValue(
        RuleTrigger.values,
        map['trigger'],
        RuleTrigger.sleepLow,
      ),
      conditionKey: map['conditionKey']! as String,
      recommendationIdentifiers: _stringList(map['recommendationIdentifiers']),
      enabled: map['enabled'] as bool? ?? true,
    );
  }

  factory RuleTemplate.fromJson(Map<String, Object?> json) =>
      RuleTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'trigger': trigger.name,
    'conditionKey': conditionKey,
    'recommendationIdentifiers': recommendationIdentifiers,
    'enabled': enabled,
  };

  KnowledgeValidationResult validate() {
    final issues = <KnowledgeValidationIssue>[];
    _required(identifier, 'rule_missing_identifier', 'Rule identifier', issues);
    _required(title, 'rule_missing_title', 'Rule title', issues);
    _required(
      conditionKey,
      'rule_missing_condition',
      'Rule condition key',
      issues,
    );
    return KnowledgeValidationResult.invalid(issues);
  }

  @override
  bool operator ==(Object other) =>
      other is RuleTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class PhaseDefinition {
  PhaseDefinition({
    required this.phaseNumber,
    required this.title,
    required this.description,
    required this.startDay,
    required this.endDay,
    required List<String> goals,
    required List<String> priorityHabitIdentifiers,
    required this.recommendedFocus,
  }) : goals = List.unmodifiable(goals),
       priorityHabitIdentifiers = List.unmodifiable(priorityHabitIdentifiers);

  final int phaseNumber;
  final String title;
  final String description;
  final int startDay;
  final int endDay;
  final List<String> goals;
  final List<String> priorityHabitIdentifiers;
  final String recommendedFocus;

  bool containsDay(int dayNumber) =>
      dayNumber >= startDay && dayNumber <= endDay;

  PhaseDefinition copyWith({
    int? phaseNumber,
    String? title,
    String? description,
    int? startDay,
    int? endDay,
    List<String>? goals,
    List<String>? priorityHabitIdentifiers,
    String? recommendedFocus,
  }) {
    return PhaseDefinition(
      phaseNumber: phaseNumber ?? this.phaseNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      startDay: startDay ?? this.startDay,
      endDay: endDay ?? this.endDay,
      goals: goals ?? this.goals,
      priorityHabitIdentifiers:
          priorityHabitIdentifiers ?? this.priorityHabitIdentifiers,
      recommendedFocus: recommendedFocus ?? this.recommendedFocus,
    );
  }

  factory PhaseDefinition.fromMap(Map<String, Object?> map) {
    return PhaseDefinition(
      phaseNumber: _intValue(map['phaseNumber']),
      title: map['title']! as String,
      description: map['description']! as String,
      startDay: _intValue(map['startDay']),
      endDay: _intValue(map['endDay']),
      goals: _stringList(map['goals']),
      priorityHabitIdentifiers: _stringList(map['priorityHabitIdentifiers']),
      recommendedFocus: map['recommendedFocus']! as String,
    );
  }

  factory PhaseDefinition.fromJson(Map<String, Object?> json) =>
      PhaseDefinition.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'phaseNumber': phaseNumber,
    'title': title,
    'description': description,
    'startDay': startDay,
    'endDay': endDay,
    'goals': goals,
    'priorityHabitIdentifiers': priorityHabitIdentifiers,
    'recommendedFocus': recommendedFocus,
  };

  KnowledgeValidationResult validate() {
    final issues = <KnowledgeValidationIssue>[];
    _required(title, 'phase_missing_title', 'Phase title', issues);
    if (phaseNumber < 1) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'invalid_phase_number',
          message: 'Phase number must be positive.',
        ),
      );
    }
    if (startDay < 1 || endDay > 365 || startDay > endDay) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'invalid_phase_range',
          message: 'Phase day range must sit inside days 1-365.',
        ),
      );
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  @override
  bool operator ==(Object other) =>
      other is PhaseDefinition && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class RecommendationTemplate {
  RecommendationTemplate({
    required this.identifier,
    required this.title,
    required this.message,
    required this.category,
    required this.priority,
  });

  final String identifier;
  final String title;
  final String message;
  final KnowledgeCategory category;
  final KnowledgePriority priority;

  RecommendationTemplate copyWith({
    String? identifier,
    String? title,
    String? message,
    KnowledgeCategory? category,
    KnowledgePriority? priority,
  }) {
    return RecommendationTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      message: message ?? this.message,
      category: category ?? this.category,
      priority: priority ?? this.priority,
    );
  }

  factory RecommendationTemplate.fromMap(Map<String, Object?> map) {
    return RecommendationTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      message: map['message']! as String,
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
    );
  }

  factory RecommendationTemplate.fromJson(Map<String, Object?> json) =>
      RecommendationTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'message': message,
    'category': category.name,
    'priority': priority.name,
  };

  KnowledgeValidationResult validate() {
    final issues = <KnowledgeValidationIssue>[];
    _required(
      identifier,
      'recommendation_missing_identifier',
      'Recommendation identifier',
      issues,
    );
    _required(
      title,
      'recommendation_missing_title',
      'Recommendation title',
      issues,
    );
    _required(
      message,
      'recommendation_missing_message',
      'Recommendation message',
      issues,
    );
    return KnowledgeValidationResult.invalid(issues);
  }

  @override
  bool operator ==(Object other) =>
      other is RecommendationTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}
