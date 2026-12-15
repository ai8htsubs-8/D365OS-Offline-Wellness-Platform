import '../models/transformation_models.dart';

final class TransformationSnapshotValidator {
  const TransformationSnapshotValidator();

  void validate(TransformationSnapshot snapshot) {
    if (!_datePattern.hasMatch(snapshot.date)) {
      throw ArgumentError('Transformation snapshot date must be yyyy-MM-dd');
    }
    final scores = <String, double>{
      'overallTransformationScore': snapshot.overallTransformationScore,
      'disciplineScore': snapshot.disciplineScore,
      'healthScore': snapshot.healthScore,
      'exerciseScore': snapshot.exerciseScore,
      'nutritionScore': snapshot.nutritionScore,
      'recoveryScore': snapshot.recoveryScore,
      'appearanceScore': snapshot.appearanceScore,
      'adherenceScore': snapshot.adherenceScore,
      'momentumScore': snapshot.momentumScore,
      'readinessScore': snapshot.readinessScore,
    };
    for (final entry in scores.entries) {
      if (entry.value < 0 || entry.value > 100) {
        throw ArgumentError('${entry.key} must be between 0 and 100');
      }
    }
    if (snapshot.nextBestAction.title.trim().isEmpty) {
      throw ArgumentError('Transformation next best action is required');
    }
  }

  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
}
