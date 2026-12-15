part of 'knowledge_models.dart';

final class HabitDefinition {
  HabitDefinition({
    required this.identifier,
    required this.title,
    required this.description,
    required this.category,
    required this.frequency,
    required this.defaultTarget,
    required this.units,
    required this.priority,
    required this.minimumLevel,
    required this.maximumLevel,
    required this.enabled,
  });

  final String identifier;
  final String title;
  final String description;
  final KnowledgeCategory category;
  final KnowledgeFrequency frequency;
  final double defaultTarget;
  final String units;
  final KnowledgePriority priority;
  final int minimumLevel;
  final int maximumLevel;
  final bool enabled;

  HabitDefinition copyWith({
    String? identifier,
    String? title,
    String? description,
    KnowledgeCategory? category,
    KnowledgeFrequency? frequency,
    double? defaultTarget,
    String? units,
    KnowledgePriority? priority,
    int? minimumLevel,
    int? maximumLevel,
    bool? enabled,
  }) {
    return HabitDefinition(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      defaultTarget: defaultTarget ?? this.defaultTarget,
      units: units ?? this.units,
      priority: priority ?? this.priority,
      minimumLevel: minimumLevel ?? this.minimumLevel,
      maximumLevel: maximumLevel ?? this.maximumLevel,
      enabled: enabled ?? this.enabled,
    );
  }

  factory HabitDefinition.fromMap(Map<String, Object?> map) {
    return HabitDefinition(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      category: _enumValue(
        KnowledgeCategory.values,
        map['category'],
        KnowledgeCategory.discipline,
      ),
      frequency: _enumValue(
        KnowledgeFrequency.values,
        map['frequency'],
        KnowledgeFrequency.daily,
      ),
      defaultTarget: _doubleValue(map['defaultTarget']),
      units: map['units']! as String,
      priority: _enumValue(
        KnowledgePriority.values,
        map['priority'],
        KnowledgePriority.normal,
      ),
      minimumLevel: _intValue(map['minimumLevel']),
      maximumLevel: _intValue(map['maximumLevel']),
      enabled: map['enabled'] as bool? ?? true,
    );
  }

  factory HabitDefinition.fromJson(Map<String, Object?> json) =>
      HabitDefinition.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'category': category.name,
    'frequency': frequency.name,
    'defaultTarget': defaultTarget,
    'units': units,
    'priority': priority.name,
    'minimumLevel': minimumLevel,
    'maximumLevel': maximumLevel,
    'enabled': enabled,
  };

  KnowledgeValidationResult validate() {
    final issues = <KnowledgeValidationIssue>[];
    _required(
      identifier,
      'habit_missing_identifier',
      'Habit identifier',
      issues,
    );
    _required(title, 'habit_missing_title', 'Habit title', issues);
    if (minimumLevel > maximumLevel) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'invalid_habit_level_range',
          message: 'Habit minimum level cannot exceed maximum level.',
        ),
      );
    }
    if (defaultTarget < 0) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'invalid_habit_target',
          message: 'Habit default target cannot be negative.',
        ),
      );
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  @override
  bool operator ==(Object other) =>
      other is HabitDefinition && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}
