import '../models/recovery_models.dart';

final class RecoveryRecommendationGenerator {
  const RecoveryRecommendationGenerator();

  List<RecoveryWarning> warnings({
    required RecoveryScore score,
    required RecoveryReadiness readiness,
  }) {
    final items = <RecoveryWarning>[];
    if (score.sleep < 70) {
      items.add(
        const RecoveryWarning(
          title: 'Poor sleep',
          message: 'Sleep completion is below the recovery target.',
          priority: 0,
          factor: RecoveryFactorType.sleep,
        ),
      );
    }
    if (score.hydration < 70) {
      items.add(
        const RecoveryWarning(
          title: 'Low hydration',
          message: 'Hydration is not sufficient for strong execution.',
          priority: 0,
          factor: RecoveryFactorType.hydration,
        ),
      );
    }
    if (score.smoking < 60) {
      items.add(
        const RecoveryWarning(
          title: 'High smoking',
          message: 'Smoking behaviour is reducing recovery capacity.',
          priority: 1,
          factor: RecoveryFactorType.smoking,
        ),
      );
    }
    if (score.nutrition < 50) {
      items.add(
        const RecoveryWarning(
          title: 'Incomplete nutrition',
          message: 'Nutrition support is materially incomplete today.',
          priority: 1,
          factor: RecoveryFactorType.nutrition,
        ),
      );
    }
    if (score.recoveryRoutine < 50) {
      items.add(
        const RecoveryWarning(
          title: 'Missed recovery routine',
          message: 'Recovery-focused routines are behind today.',
          priority: 2,
          factor: RecoveryFactorType.recoveryRoutine,
        ),
      );
    }
    if (readiness.downgradeWorkoutIntensity) {
      items.add(
        const RecoveryWarning(
          title: 'Intensity downgrade',
          message: 'Body state does not support intense exercise today.',
          priority: 0,
          factor: RecoveryFactorType.workoutIntensity,
        ),
      );
    }
    items.sort((left, right) => left.priority.compareTo(right.priority));
    return List<RecoveryWarning>.unmodifiable(items);
  }

  List<RecoveryRecommendation> recommendations({
    required RecoveryScore score,
    required RecoveryReadiness readiness,
  }) {
    final items = <RecoveryRecommendation>[];
    if (score.hydration < 100) {
      items.add(
        const RecoveryRecommendation(
          title: 'Recovery',
          message: 'Increase water intake before increasing intensity.',
          priority: 0,
          factor: RecoveryFactorType.hydration,
        ),
      );
    }
    if (score.sleep < 100) {
      items.add(
        const RecoveryRecommendation(
          title: 'Recovery',
          message: 'Prioritize sleep tonight and protect wind-down time.',
          priority: 0,
          factor: RecoveryFactorType.sleep,
        ),
      );
    }
    if (readiness.downgradeWorkoutIntensity) {
      items.add(
        const RecoveryRecommendation(
          title: 'Recovery',
          message: 'Reduce workout intensity or schedule mobility work.',
          priority: 0,
          factor: RecoveryFactorType.workoutIntensity,
        ),
      );
    }
    if (score.nutrition < 70) {
      items.add(
        const RecoveryRecommendation(
          title: 'Recovery',
          message: 'Complete nutrition basics before judging readiness.',
          priority: 1,
          factor: RecoveryFactorType.nutrition,
        ),
      );
    }
    if (score.recoveryRoutine < 70) {
      items.add(
        const RecoveryRecommendation(
          title: 'Recovery',
          message: 'Complete a recovery routine or mobility session.',
          priority: 1,
          factor: RecoveryFactorType.recoveryRoutine,
        ),
      );
    }
    if (items.isEmpty) {
      items.add(
        const RecoveryRecommendation(
          title: 'Recovery',
          message: 'Maintain recovery rhythm and execute the plan.',
          priority: 2,
        ),
      );
    }
    items.sort((left, right) => left.priority.compareTo(right.priority));
    return List<RecoveryRecommendation>.unmodifiable(items.take(6));
  }

  String nextAction({
    required RecoveryScore score,
    required List<RecoveryRecommendation> recommendations,
  }) {
    if (score.hydration < 70) {
      return 'Increase water intake';
    }
    if (score.sleep < 70) {
      return 'Prioritize sleep tonight';
    }
    if (score.workoutIntensity < 55) {
      return 'Delay intense exercise';
    }
    if (score.nutrition < 70) {
      return 'Complete nutrition basics';
    }
    if (score.recoveryRoutine < 70) {
      return 'Schedule mobility session';
    }
    return recommendations.isEmpty
        ? 'Maintain recovery rhythm'
        : recommendations.first.message;
  }
}
