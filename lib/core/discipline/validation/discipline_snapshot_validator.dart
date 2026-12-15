import '../models/discipline_snapshot.dart';

final class DisciplineSnapshotValidator {
  const DisciplineSnapshotValidator();

  void validate(DisciplineSnapshot snapshot) {
    if (snapshot.date.isEmpty) {
      throw ArgumentError('Snapshot date is required');
    }
    for (final entry in <String, double>{
      'overallScore': snapshot.overallScore,
      'movementScore': snapshot.movementScore,
      'hydrationScore': snapshot.hydrationScore,
      'sleepScore': snapshot.sleepScore,
      'nutritionScore': snapshot.nutritionScore,
      'appearanceScore': snapshot.appearanceScore,
      'smokingScore': snapshot.smokingScore,
      'routineScore': snapshot.routineScore,
      'missionScore': snapshot.missionScore,
      'completionScore': snapshot.completionScore,
      'consistencyScore': snapshot.consistencyScore,
    }.entries) {
      if (entry.value < 0 || entry.value > 100) {
        throw ArgumentError('${entry.key} must be between 0 and 100');
      }
    }
  }
}
