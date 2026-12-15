part of 'knowledge_models.dart';

final class WorkoutTemplate {
  WorkoutTemplate({
    required this.identifier,
    required this.title,
    required this.description,
    required this.focusArea,
    required List<String> exerciseNames,
    required this.durationMinutes,
    required this.difficultyLevel,
  }) : exerciseNames = List.unmodifiable(exerciseNames);

  final String identifier;
  final String title;
  final String description;
  final String focusArea;
  final List<String> exerciseNames;
  final int durationMinutes;
  final int difficultyLevel;

  WorkoutTemplate copyWith({
    String? identifier,
    String? title,
    String? description,
    String? focusArea,
    List<String>? exerciseNames,
    int? durationMinutes,
    int? difficultyLevel,
  }) {
    return WorkoutTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      focusArea: focusArea ?? this.focusArea,
      exerciseNames: exerciseNames ?? this.exerciseNames,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      difficultyLevel: difficultyLevel ?? this.difficultyLevel,
    );
  }

  factory WorkoutTemplate.fromMap(Map<String, Object?> map) {
    return WorkoutTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      focusArea: map['focusArea']! as String,
      exerciseNames: _stringList(map['exerciseNames']),
      durationMinutes: _intValue(map['durationMinutes']),
      difficultyLevel: _intValue(map['difficultyLevel']),
    );
  }

  factory WorkoutTemplate.fromJson(Map<String, Object?> json) =>
      WorkoutTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'focusArea': focusArea,
    'exerciseNames': exerciseNames,
    'durationMinutes': durationMinutes,
    'difficultyLevel': difficultyLevel,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'workout_missing_identifier',
    titleCode: 'workout_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is WorkoutTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class MealTemplate {
  MealTemplate({
    required this.identifier,
    required this.title,
    required this.description,
    required this.mealType,
    required this.proteinGrams,
    required this.calories,
  });

  final String identifier;
  final String title;
  final String description;
  final String mealType;
  final double proteinGrams;
  final int calories;

  MealTemplate copyWith({
    String? identifier,
    String? title,
    String? description,
    String? mealType,
    double? proteinGrams,
    int? calories,
  }) {
    return MealTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      mealType: mealType ?? this.mealType,
      proteinGrams: proteinGrams ?? this.proteinGrams,
      calories: calories ?? this.calories,
    );
  }

  factory MealTemplate.fromMap(Map<String, Object?> map) {
    return MealTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      mealType: map['mealType']! as String,
      proteinGrams: _doubleValue(map['proteinGrams']),
      calories: _intValue(map['calories']),
    );
  }

  factory MealTemplate.fromJson(Map<String, Object?> json) =>
      MealTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'mealType': mealType,
    'proteinGrams': proteinGrams,
    'calories': calories,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'meal_missing_identifier',
    titleCode: 'meal_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is MealTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class HydrationTemplate {
  HydrationTemplate({
    required this.identifier,
    required this.title,
    required this.targetMl,
    required this.minimumMl,
    required this.frequency,
  });

  final String identifier;
  final String title;
  final int targetMl;
  final int minimumMl;
  final KnowledgeFrequency frequency;

  HydrationTemplate copyWith({
    String? identifier,
    String? title,
    int? targetMl,
    int? minimumMl,
    KnowledgeFrequency? frequency,
  }) {
    return HydrationTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      targetMl: targetMl ?? this.targetMl,
      minimumMl: minimumMl ?? this.minimumMl,
      frequency: frequency ?? this.frequency,
    );
  }

  factory HydrationTemplate.fromMap(Map<String, Object?> map) {
    return HydrationTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      targetMl: _intValue(map['targetMl']),
      minimumMl: _intValue(map['minimumMl']),
      frequency: _enumValue(
        KnowledgeFrequency.values,
        map['frequency'],
        KnowledgeFrequency.daily,
      ),
    );
  }

  factory HydrationTemplate.fromJson(Map<String, Object?> json) =>
      HydrationTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'targetMl': targetMl,
    'minimumMl': minimumMl,
    'frequency': frequency.name,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'hydration_missing_identifier',
    titleCode: 'hydration_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is HydrationTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class SleepTemplate {
  SleepTemplate({
    required this.identifier,
    required this.title,
    required this.targetMinutes,
    required this.minimumMinutes,
    required this.windDownMinutes,
  });

  final String identifier;
  final String title;
  final int targetMinutes;
  final int minimumMinutes;
  final int windDownMinutes;

  SleepTemplate copyWith({
    String? identifier,
    String? title,
    int? targetMinutes,
    int? minimumMinutes,
    int? windDownMinutes,
  }) {
    return SleepTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      minimumMinutes: minimumMinutes ?? this.minimumMinutes,
      windDownMinutes: windDownMinutes ?? this.windDownMinutes,
    );
  }

  factory SleepTemplate.fromMap(Map<String, Object?> map) {
    return SleepTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      targetMinutes: _intValue(map['targetMinutes']),
      minimumMinutes: _intValue(map['minimumMinutes']),
      windDownMinutes: _intValue(map['windDownMinutes']),
    );
  }

  factory SleepTemplate.fromJson(Map<String, Object?> json) =>
      SleepTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'targetMinutes': targetMinutes,
    'minimumMinutes': minimumMinutes,
    'windDownMinutes': windDownMinutes,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'sleep_missing_identifier',
    titleCode: 'sleep_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is SleepTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class SmokingTemplate {
  SmokingTemplate({
    required this.identifier,
    required this.title,
    required this.targetMaxCigarettes,
    required this.trackingPrompt,
    required this.reductionStep,
  });

  final String identifier;
  final String title;
  final int targetMaxCigarettes;
  final String trackingPrompt;
  final int reductionStep;

  SmokingTemplate copyWith({
    String? identifier,
    String? title,
    int? targetMaxCigarettes,
    String? trackingPrompt,
    int? reductionStep,
  }) {
    return SmokingTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      targetMaxCigarettes: targetMaxCigarettes ?? this.targetMaxCigarettes,
      trackingPrompt: trackingPrompt ?? this.trackingPrompt,
      reductionStep: reductionStep ?? this.reductionStep,
    );
  }

  factory SmokingTemplate.fromMap(Map<String, Object?> map) {
    return SmokingTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      targetMaxCigarettes: _intValue(map['targetMaxCigarettes']),
      trackingPrompt: map['trackingPrompt']! as String,
      reductionStep: _intValue(map['reductionStep']),
    );
  }

  factory SmokingTemplate.fromJson(Map<String, Object?> json) =>
      SmokingTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'targetMaxCigarettes': targetMaxCigarettes,
    'trackingPrompt': trackingPrompt,
    'reductionStep': reductionStep,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'smoking_missing_identifier',
    titleCode: 'smoking_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is SmokingTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class GroomingTemplate {
  GroomingTemplate({
    required this.identifier,
    required this.title,
    required this.intervalDays,
    required this.category,
    required this.habitIdentifier,
  });

  final String identifier;
  final String title;
  final int intervalDays;
  final KnowledgeCategory category;
  final String habitIdentifier;

  GroomingTemplate copyWith({
    String? identifier,
    String? title,
    int? intervalDays,
    KnowledgeCategory? category,
    String? habitIdentifier,
  }) {
    return GroomingTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      intervalDays: intervalDays ?? this.intervalDays,
      category: category ?? this.category,
      habitIdentifier: habitIdentifier ?? this.habitIdentifier,
    );
  }

  factory GroomingTemplate.fromMap(Map<String, Object?> map) {
    return GroomingTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      intervalDays: _intValue(map['intervalDays']),
      category: _enumValue(
        KnowledgeCategory.values,
        map['category'],
        KnowledgeCategory.grooming,
      ),
      habitIdentifier: map['habitIdentifier']! as String,
    );
  }

  factory GroomingTemplate.fromJson(Map<String, Object?> json) =>
      GroomingTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'intervalDays': intervalDays,
    'category': category.name,
    'habitIdentifier': habitIdentifier,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'grooming_missing_identifier',
    titleCode: 'grooming_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is GroomingTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class ScalpCareTemplate {
  ScalpCareTemplate({
    required this.identifier,
    required this.title,
    required this.frequency,
    required List<String> steps,
    required this.habitIdentifier,
  }) : steps = List.unmodifiable(steps);

  final String identifier;
  final String title;
  final KnowledgeFrequency frequency;
  final List<String> steps;
  final String habitIdentifier;

  ScalpCareTemplate copyWith({
    String? identifier,
    String? title,
    KnowledgeFrequency? frequency,
    List<String>? steps,
    String? habitIdentifier,
  }) {
    return ScalpCareTemplate(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      frequency: frequency ?? this.frequency,
      steps: steps ?? this.steps,
      habitIdentifier: habitIdentifier ?? this.habitIdentifier,
    );
  }

  factory ScalpCareTemplate.fromMap(Map<String, Object?> map) {
    return ScalpCareTemplate(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      frequency: _enumValue(
        KnowledgeFrequency.values,
        map['frequency'],
        KnowledgeFrequency.daily,
      ),
      steps: _stringList(map['steps']),
      habitIdentifier: map['habitIdentifier']! as String,
    );
  }

  factory ScalpCareTemplate.fromJson(Map<String, Object?> json) =>
      ScalpCareTemplate.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'frequency': frequency.name,
    'steps': steps,
    'habitIdentifier': habitIdentifier,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'scalp_missing_identifier',
    titleCode: 'scalp_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is ScalpCareTemplate && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class AchievementDefinition {
  AchievementDefinition({
    required this.identifier,
    required this.title,
    required this.description,
    required this.triggerKey,
    required this.targetValue,
  });

  final String identifier;
  final String title;
  final String description;
  final String triggerKey;
  final double targetValue;

  AchievementDefinition copyWith({
    String? identifier,
    String? title,
    String? description,
    String? triggerKey,
    double? targetValue,
  }) {
    return AchievementDefinition(
      identifier: identifier ?? this.identifier,
      title: title ?? this.title,
      description: description ?? this.description,
      triggerKey: triggerKey ?? this.triggerKey,
      targetValue: targetValue ?? this.targetValue,
    );
  }

  factory AchievementDefinition.fromMap(Map<String, Object?> map) {
    return AchievementDefinition(
      identifier: map['identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      triggerKey: map['triggerKey']! as String,
      targetValue: _doubleValue(map['targetValue']),
    );
  }

  factory AchievementDefinition.fromJson(Map<String, Object?> json) =>
      AchievementDefinition.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'title': title,
    'description': description,
    'triggerKey': triggerKey,
    'targetValue': targetValue,
  };

  KnowledgeValidationResult validate() => _basicValidation(
    identifier: identifier,
    title: title,
    identifierCode: 'achievement_missing_identifier',
    titleCode: 'achievement_missing_title',
  );

  @override
  bool operator ==(Object other) =>
      other is AchievementDefinition && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}

final class ScoringDefinition {
  ScoringDefinition({
    required this.identifier,
    required this.category,
    required this.weight,
    required this.minimumValue,
    required this.maximumValue,
    required this.description,
  });

  final String identifier;
  final ScoreCategory category;
  final double weight;
  final double minimumValue;
  final double maximumValue;
  final String description;

  ScoringDefinition copyWith({
    String? identifier,
    ScoreCategory? category,
    double? weight,
    double? minimumValue,
    double? maximumValue,
    String? description,
  }) {
    return ScoringDefinition(
      identifier: identifier ?? this.identifier,
      category: category ?? this.category,
      weight: weight ?? this.weight,
      minimumValue: minimumValue ?? this.minimumValue,
      maximumValue: maximumValue ?? this.maximumValue,
      description: description ?? this.description,
    );
  }

  factory ScoringDefinition.fromMap(Map<String, Object?> map) {
    return ScoringDefinition(
      identifier: map['identifier']! as String,
      category: _enumValue(
        ScoreCategory.values,
        map['category'],
        ScoreCategory.discipline,
      ),
      weight: _doubleValue(map['weight']),
      minimumValue: _doubleValue(map['minimumValue']),
      maximumValue: _doubleValue(map['maximumValue']),
      description: map['description']! as String,
    );
  }

  factory ScoringDefinition.fromJson(Map<String, Object?> json) =>
      ScoringDefinition.fromMap(json);

  Map<String, Object?> toMap() => toJson();

  Map<String, Object?> toJson() => <String, Object?>{
    'identifier': identifier,
    'category': category.name,
    'weight': weight,
    'minimumValue': minimumValue,
    'maximumValue': maximumValue,
    'description': description,
  };

  KnowledgeValidationResult validate() {
    final issues = <KnowledgeValidationIssue>[];
    _required(
      identifier,
      'scoring_missing_identifier',
      'Scoring identifier',
      issues,
    );
    if (weight < 0) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'invalid_scoring_weight',
          message: 'Scoring weight cannot be negative.',
        ),
      );
    }
    if (minimumValue > maximumValue) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'invalid_scoring_range',
          message: 'Scoring minimum cannot exceed maximum.',
        ),
      );
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  @override
  bool operator ==(Object other) =>
      other is ScoringDefinition && _jsonEquals(other.toJson(), toJson());

  @override
  int get hashCode => _jsonHash(toJson());
}
