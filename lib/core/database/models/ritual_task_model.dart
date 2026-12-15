import '../enums/database_enums.dart';
import 'model_helpers.dart';

final class RitualTaskModel {
  const RitualTaskModel({
    this.id,
    this.dailyPlanId,
    required this.taskDate,
    required this.category,
    required this.title,
    this.description,
    this.targetValue,
    this.targetUnit,
    this.actualValue,
    this.actualUnit,
    required this.status,
    required this.priority,
    this.scheduledTime,
    this.completedAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory RitualTaskModel.create({
    int? dailyPlanId,
    required String taskDate,
    required TaskCategory category,
    required String title,
    String? description,
    double? targetValue,
    String? targetUnit,
    TaskStatus status = TaskStatus.pending,
    TaskPriority priority = TaskPriority.normal,
    String? scheduledTime,
    String? notes,
  }) {
    final now = utcNowIso();
    return RitualTaskModel(
      dailyPlanId: dailyPlanId,
      taskDate: taskDate,
      category: category,
      title: title,
      description: description,
      targetValue: targetValue,
      targetUnit: targetUnit,
      status: status,
      priority: priority,
      scheduledTime: scheduledTime,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
  }

  final int? id;
  final int? dailyPlanId;
  final String taskDate;
  final TaskCategory category;
  final String title;
  final String? description;
  final double? targetValue;
  final String? targetUnit;
  final double? actualValue;
  final String? actualUnit;
  final TaskStatus status;
  final TaskPriority priority;
  final String? scheduledTime;
  final String? completedAt;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;

  factory RitualTaskModel.fromMap(Map<String, Object?> map) {
    return RitualTaskModel(
      id: map['id'] as int?,
      dailyPlanId: map['daily_plan_id'] as int?,
      taskDate: map['task_date']! as String,
      category: enumFromName(
        TaskCategory.values,
        map['category']! as String,
        TaskCategory.custom,
      ),
      title: map['title']! as String,
      description: map['description'] as String?,
      targetValue: (map['target_value'] as num?)?.toDouble(),
      targetUnit: map['target_unit'] as String?,
      actualValue: (map['actual_value'] as num?)?.toDouble(),
      actualUnit: map['actual_unit'] as String?,
      status: enumFromName(
        TaskStatus.values,
        map['status']! as String,
        TaskStatus.pending,
      ),
      priority: enumFromName(
        TaskPriority.values,
        map['priority']! as String,
        TaskPriority.normal,
      ),
      scheduledTime: map['scheduled_time'] as String?,
      completedAt: map['completed_at'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at']! as String,
      updatedAt: map['updated_at']! as String,
      deletedAt: map['deleted_at'] as String?,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'daily_plan_id': dailyPlanId,
    'task_date': taskDate,
    'category': category.name,
    'title': title,
    'description': description,
    'target_value': targetValue,
    'target_unit': targetUnit,
    'actual_value': actualValue,
    'actual_unit': actualUnit,
    'status': status.name,
    'priority': priority.name,
    'scheduled_time': scheduledTime,
    'completed_at': completedAt,
    'notes': notes,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'deleted_at': deletedAt,
  };

  RitualTaskModel copyWith({
    int? id,
    TaskStatus? status,
    String? completedAt,
    double? actualValue,
    String? actualUnit,
    String? deletedAt,
    String? updatedAt,
  }) {
    return RitualTaskModel(
      id: id ?? this.id,
      dailyPlanId: dailyPlanId,
      taskDate: taskDate,
      category: category,
      title: title,
      description: description,
      targetValue: targetValue,
      targetUnit: targetUnit,
      actualValue: actualValue ?? this.actualValue,
      actualUnit: actualUnit ?? this.actualUnit,
      status: status ?? this.status,
      priority: priority,
      scheduledTime: scheduledTime,
      completedAt: completedAt ?? this.completedAt,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RitualTaskModel && mapEquals(other.toMap(), toMap());

  @override
  int get hashCode => mapHash(toMap());
}
