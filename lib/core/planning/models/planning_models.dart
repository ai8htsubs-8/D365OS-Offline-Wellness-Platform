import 'dart:convert';

import '../../database/enums/database_enums.dart';
import '../../database/models/model_helpers.dart';
import '../../database/models/ritual_task_model.dart';
import '../../knowledge/models/knowledge_models.dart';

enum JourneyStatus { notStarted, active, completed }

final class JourneyState {
  const JourneyState({
    required this.journeyStartDate,
    required this.today,
    required this.currentDayNumber,
    required this.currentPhase,
    required this.daysCompleted,
    required this.daysRemaining,
    required this.phaseProgress,
    required this.overallProgress,
    required this.journeyStatus,
  });

  final DateTime journeyStartDate;
  final DateTime today;
  final int currentDayNumber;
  final PhaseDefinition currentPhase;
  final int daysCompleted;
  final int daysRemaining;
  final double phaseProgress;
  final double overallProgress;
  final JourneyStatus journeyStatus;
}

final class MissionInstance {
  const MissionInstance({
    this.id,
    required this.templateIdentifier,
    required this.title,
    required this.description,
    required this.focusArea,
    required this.priority,
    required this.recommendedHabits,
    required this.generatedDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MissionInstance.create({
    required String templateIdentifier,
    required String title,
    required String description,
    required String focusArea,
    required KnowledgePriority priority,
    required List<String> recommendedHabits,
    required DateTime generatedDate,
  }) {
    final now = utcNowIso();
    return MissionInstance(
      templateIdentifier: templateIdentifier,
      title: title,
      description: description,
      focusArea: focusArea,
      priority: priority,
      recommendedHabits: List.unmodifiable(recommendedHabits),
      generatedDate: _dateOnlyUtc(generatedDate),
      createdAt: now,
      updatedAt: now,
    );
  }

  final int? id;
  final String templateIdentifier;
  final String title;
  final String description;
  final String focusArea;
  final KnowledgePriority priority;
  final List<String> recommendedHabits;
  final DateTime generatedDate;
  final String createdAt;
  final String updatedAt;

  String get localDate => localDateFromDateTime(generatedDate);

  MissionInstance copyWith({int? id, String? updatedAt}) {
    return MissionInstance(
      id: id ?? this.id,
      templateIdentifier: templateIdentifier,
      title: title,
      description: description,
      focusArea: focusArea,
      priority: priority,
      recommendedHabits: recommendedHabits,
      generatedDate: generatedDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory MissionInstance.fromMap(Map<String, Object?> map) {
    return MissionInstance(
      id: map['id'] as int?,
      templateIdentifier: map['template_identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      focusArea: map['focus_area']! as String,
      priority: _knowledgePriority(map['priority']! as String),
      recommendedHabits: _decodeStringList(
        map['recommended_habits_json']! as String,
      ),
      generatedDate: DateTime.parse(map['mission_date']! as String).toUtc(),
      createdAt: map['created_at']! as String,
      updatedAt: map['updated_at']! as String,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'mission_date': localDate,
    'template_identifier': templateIdentifier,
    'title': title,
    'description': description,
    'focus_area': focusArea,
    'priority': priority.name,
    'recommended_habits_json': jsonEncode(recommendedHabits),
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

final class RoutineInstance {
  const RoutineInstance({
    this.id,
    required this.identifier,
    required this.title,
    required this.description,
    required this.habitIdentifiers,
    required this.generatedDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RoutineInstance.fromDefinition({
    required RoutineDefinition definition,
    required DateTime generatedDate,
  }) {
    final now = utcNowIso();
    return RoutineInstance(
      identifier: definition.identifier,
      title: definition.title,
      description: definition.description,
      habitIdentifiers: definition.habitIdentifiers,
      generatedDate: _dateOnlyUtc(generatedDate),
      createdAt: now,
      updatedAt: now,
    );
  }

  final int? id;
  final String identifier;
  final String title;
  final String description;
  final List<String> habitIdentifiers;
  final DateTime generatedDate;
  final String createdAt;
  final String updatedAt;

  String get localDate => localDateFromDateTime(generatedDate);

  RoutineInstance copyWith({int? id, String? updatedAt}) {
    return RoutineInstance(
      id: id ?? this.id,
      identifier: identifier,
      title: title,
      description: description,
      habitIdentifiers: habitIdentifiers,
      generatedDate: generatedDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory RoutineInstance.fromMap(Map<String, Object?> map) {
    return RoutineInstance(
      id: map['id'] as int?,
      identifier: map['routine_identifier']! as String,
      title: map['title']! as String,
      description: map['description']! as String,
      habitIdentifiers: _decodeStringList(
        map['habit_identifiers_json']! as String,
      ),
      generatedDate: DateTime.parse(map['routine_date']! as String).toUtc(),
      createdAt: map['created_at']! as String,
      updatedAt: map['updated_at']! as String,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'routine_date': localDate,
    'routine_identifier': identifier,
    'title': title,
    'description': description,
    'habit_identifiers_json': jsonEncode(habitIdentifiers),
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

final class PlanningRuleResult {
  const PlanningRuleResult({
    required this.recommendations,
    required this.warnings,
    required this.priorityOrder,
    required this.recoverySuggestions,
  });

  final List<RecommendationTemplate> recommendations;
  final List<String> warnings;
  final List<String> priorityOrder;
  final List<String> recoverySuggestions;
}

final class ExecutionPlanRecord {
  const ExecutionPlanRecord({
    this.id,
    required this.planDate,
    required this.missionInstanceId,
    required this.phaseNumber,
    required this.journeyDayNumber,
    required this.taskIds,
    required this.scoringCategories,
    required this.recommendationIds,
    required this.priorityOrder,
    required this.warnings,
    required this.recoverySuggestions,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String planDate;
  final int missionInstanceId;
  final int phaseNumber;
  final int journeyDayNumber;
  final List<int> taskIds;
  final List<String> scoringCategories;
  final List<String> recommendationIds;
  final List<String> priorityOrder;
  final List<String> warnings;
  final List<String> recoverySuggestions;
  final String createdAt;
  final String updatedAt;

  ExecutionPlanRecord copyWith({int? id, String? updatedAt}) {
    return ExecutionPlanRecord(
      id: id ?? this.id,
      planDate: planDate,
      missionInstanceId: missionInstanceId,
      phaseNumber: phaseNumber,
      journeyDayNumber: journeyDayNumber,
      taskIds: taskIds,
      scoringCategories: scoringCategories,
      recommendationIds: recommendationIds,
      priorityOrder: priorityOrder,
      warnings: warnings,
      recoverySuggestions: recoverySuggestions,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ExecutionPlanRecord.create({
    required String planDate,
    required int missionInstanceId,
    required int phaseNumber,
    required int journeyDayNumber,
    required List<int> taskIds,
    required List<String> scoringCategories,
    required List<String> recommendationIds,
    required List<String> priorityOrder,
    required List<String> warnings,
    required List<String> recoverySuggestions,
  }) {
    final now = utcNowIso();
    return ExecutionPlanRecord(
      planDate: planDate,
      missionInstanceId: missionInstanceId,
      phaseNumber: phaseNumber,
      journeyDayNumber: journeyDayNumber,
      taskIds: List.unmodifiable(taskIds),
      scoringCategories: List.unmodifiable(scoringCategories),
      recommendationIds: List.unmodifiable(recommendationIds),
      priorityOrder: List.unmodifiable(priorityOrder),
      warnings: List.unmodifiable(warnings),
      recoverySuggestions: List.unmodifiable(recoverySuggestions),
      createdAt: now,
      updatedAt: now,
    );
  }

  factory ExecutionPlanRecord.fromMap(Map<String, Object?> map) {
    return ExecutionPlanRecord(
      id: map['id'] as int?,
      planDate: map['plan_date']! as String,
      missionInstanceId: map['mission_instance_id']! as int,
      phaseNumber: map['phase_number']! as int,
      journeyDayNumber: map['journey_day_number']! as int,
      taskIds: _decodeIntList(map['task_ids_json']! as String),
      scoringCategories: _decodeStringList(
        map['scoring_categories_json']! as String,
      ),
      recommendationIds: _decodeStringList(
        map['recommendation_ids_json']! as String,
      ),
      priorityOrder: _decodeStringList(map['priority_order_json']! as String),
      warnings: _decodeStringList(map['warnings_json']! as String),
      recoverySuggestions: _decodeStringList(
        map['recovery_suggestions_json']! as String,
      ),
      createdAt: map['created_at']! as String,
      updatedAt: map['updated_at']! as String,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'plan_date': planDate,
    'mission_instance_id': missionInstanceId,
    'phase_number': phaseNumber,
    'journey_day_number': journeyDayNumber,
    'task_ids_json': jsonEncode(taskIds),
    'scoring_categories_json': jsonEncode(scoringCategories),
    'recommendation_ids_json': jsonEncode(recommendationIds),
    'priority_order_json': jsonEncode(priorityOrder),
    'warnings_json': jsonEncode(warnings),
    'recovery_suggestions_json': jsonEncode(recoverySuggestions),
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

final class ExecutionPlan {
  const ExecutionPlan({
    this.id,
    required this.planDate,
    required this.mission,
    required this.phase,
    required this.journeyState,
    required this.routines,
    required this.todaysTasks,
    required this.scoringProfile,
    required this.recommendations,
    required this.priorityOrder,
    required this.warnings,
    required this.recoverySuggestions,
  });

  final int? id;
  final String planDate;
  final MissionInstance mission;
  final PhaseDefinition phase;
  final JourneyState journeyState;
  final List<RoutineInstance> routines;
  final List<RitualTaskModel> todaysTasks;
  final List<ScoringDefinition> scoringProfile;
  final List<RecommendationTemplate> recommendations;
  final List<String> priorityOrder;
  final List<String> warnings;
  final List<String> recoverySuggestions;

  ExecutionPlan copyWith({int? id}) {
    return ExecutionPlan(
      id: id ?? this.id,
      planDate: planDate,
      mission: mission,
      phase: phase,
      journeyState: journeyState,
      routines: routines,
      todaysTasks: todaysTasks,
      scoringProfile: scoringProfile,
      recommendations: recommendations,
      priorityOrder: priorityOrder,
      warnings: warnings,
      recoverySuggestions: recoverySuggestions,
    );
  }
}

TaskCategory taskCategoryFor(KnowledgeCategory category) {
  return switch (category) {
    KnowledgeCategory.hydration => TaskCategory.water,
    KnowledgeCategory.movement => TaskCategory.movement,
    KnowledgeCategory.workout => TaskCategory.fitness,
    KnowledgeCategory.nutrition => TaskCategory.nutrition,
    KnowledgeCategory.recovery => TaskCategory.recovery,
    KnowledgeCategory.appearance => TaskCategory.grooming,
    KnowledgeCategory.grooming => TaskCategory.grooming,
    KnowledgeCategory.scalp => TaskCategory.scalp,
    KnowledgeCategory.sleep => TaskCategory.sleep,
    KnowledgeCategory.smoking => TaskCategory.smoking,
    KnowledgeCategory.measurement => TaskCategory.measurement,
    KnowledgeCategory.reflection => TaskCategory.mindset,
    KnowledgeCategory.discipline => TaskCategory.mindset,
  };
}

TaskPriority taskPriorityFor(KnowledgePriority priority) {
  return switch (priority) {
    KnowledgePriority.low => TaskPriority.low,
    KnowledgePriority.normal => TaskPriority.normal,
    KnowledgePriority.high => TaskPriority.high,
    KnowledgePriority.critical => TaskPriority.critical,
  };
}

String localDateFromDateTime(DateTime value) {
  final utc = _dateOnlyUtc(value);
  return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
}

DateTime _dateOnlyUtc(DateTime value) {
  return DateTime.utc(value.year, value.month, value.day);
}

KnowledgePriority _knowledgePriority(String value) {
  return KnowledgePriority.values.firstWhere(
    (item) => item.name == value,
    orElse: () => KnowledgePriority.normal,
  );
}

List<String> _decodeStringList(String value) {
  return List<String>.unmodifiable(
    (jsonDecode(value) as List<Object?>).cast<String>(),
  );
}

List<int> _decodeIntList(String value) {
  return List<int>.unmodifiable(
    (jsonDecode(value) as List<Object?>).map((item) => (item as num).toInt()),
  );
}
