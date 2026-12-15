import '../enums/database_enums.dart';
import 'model_helpers.dart';

final class DailyPlanModel {
  const DailyPlanModel({
    this.id,
    required this.planDate,
    required this.phaseNumber,
    required this.dayNumber,
    required this.title,
    required this.focusArea,
    required this.status,
    this.disciplineScore,
    this.movementScore,
    this.fitnessScore,
    this.recoveryScore,
    this.groomingScore,
    this.nutritionScore,
    this.overallScore,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DailyPlanModel.create({
    required String planDate,
    required int phaseNumber,
    required int dayNumber,
    required String title,
    required String focusArea,
    DailyPlanStatus status = DailyPlanStatus.planned,
  }) {
    final now = utcNowIso();
    return DailyPlanModel(
      planDate: planDate,
      phaseNumber: phaseNumber,
      dayNumber: dayNumber,
      title: title,
      focusArea: focusArea,
      status: status,
      createdAt: now,
      updatedAt: now,
    );
  }

  final int? id;
  final String planDate;
  final int phaseNumber;
  final int dayNumber;
  final String title;
  final String focusArea;
  final DailyPlanStatus status;
  final double? disciplineScore;
  final double? movementScore;
  final double? fitnessScore;
  final double? recoveryScore;
  final double? groomingScore;
  final double? nutritionScore;
  final double? overallScore;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  factory DailyPlanModel.fromMap(Map<String, Object?> map) {
    return DailyPlanModel(
      id: map['id'] as int?,
      planDate: map['plan_date']! as String,
      phaseNumber: map['phase_number']! as int,
      dayNumber: map['day_number']! as int,
      title: map['title']! as String,
      focusArea: map['focus_area']! as String,
      status: enumFromName(
        DailyPlanStatus.values,
        map['status']! as String,
        DailyPlanStatus.planned,
      ),
      disciplineScore: (map['discipline_score'] as num?)?.toDouble(),
      movementScore: (map['movement_score'] as num?)?.toDouble(),
      fitnessScore: (map['fitness_score'] as num?)?.toDouble(),
      recoveryScore: (map['recovery_score'] as num?)?.toDouble(),
      groomingScore: (map['grooming_score'] as num?)?.toDouble(),
      nutritionScore: (map['nutrition_score'] as num?)?.toDouble(),
      overallScore: (map['overall_score'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      createdAt: map['created_at']! as String,
      updatedAt: map['updated_at']! as String,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'plan_date': planDate,
    'phase_number': phaseNumber,
    'day_number': dayNumber,
    'title': title,
    'focus_area': focusArea,
    'status': status.name,
    'discipline_score': disciplineScore,
    'movement_score': movementScore,
    'fitness_score': fitnessScore,
    'recovery_score': recoveryScore,
    'grooming_score': groomingScore,
    'nutrition_score': nutritionScore,
    'overall_score': overallScore,
    'notes': notes,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  DailyPlanModel copyWith({
    int? id,
    DailyPlanStatus? status,
    String? updatedAt,
  }) {
    return DailyPlanModel(
      id: id ?? this.id,
      planDate: planDate,
      phaseNumber: phaseNumber,
      dayNumber: dayNumber,
      title: title,
      focusArea: focusArea,
      status: status ?? this.status,
      disciplineScore: disciplineScore,
      movementScore: movementScore,
      fitnessScore: fitnessScore,
      recoveryScore: recoveryScore,
      groomingScore: groomingScore,
      nutritionScore: nutritionScore,
      overallScore: overallScore,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DailyPlanModel &&
      other.id == id &&
      other.toMap().toString() == toMap().toString();

  @override
  int get hashCode => Object.hashAll(toMap().values);
}
