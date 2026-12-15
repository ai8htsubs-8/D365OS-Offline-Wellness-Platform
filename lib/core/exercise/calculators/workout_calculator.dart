import 'dart:math' as math;

import '../models/exercise_models.dart';

final class WorkoutCalculator {
  const WorkoutCalculator({this.defaultBodyWeightKg = 82});

  final double defaultBodyWeightKg;

  WorkoutSummary preview(WorkoutPlan plan) {
    return complete(
      plan: plan,
      durationMinutes: plan.estimatedDurationMinutes,
      completedExercises: 0,
    );
  }

  WorkoutSummary complete({
    required WorkoutPlan plan,
    required int durationMinutes,
    int? completedExercises,
  }) {
    final totalMet = plan.exerciseGroups
        .expand((group) => group.sets)
        .fold<double>(0, (sum, set) => sum + set.exercise.met);
    final exerciseCount = math.max(plan.totalExercises, 1);
    final averageMet = totalMet / exerciseCount;
    final calories =
        (averageMet * 3.5 * defaultBodyWeightKg / 200) * durationMinutes;
    final cardioSeconds = _cardioSeconds(plan);
    final cardioMinutes = cardioSeconds / 60;
    final strengthMinutes = math.max(durationMinutes - cardioMinutes, 0);
    final steps = ((cardioMinutes * 115) + (strengthMinutes * 35)).round();
    final distanceKm = double.parse((steps * 0.00075).toStringAsFixed(2));

    return WorkoutSummary(
      durationMinutes: durationMinutes,
      estimatedCalories: double.parse(calories.toStringAsFixed(1)),
      estimatedSteps: steps,
      estimatedDistanceKm: distanceKm,
      totalExercises: plan.totalExercises,
      completedExercises: completedExercises ?? plan.totalExercises,
    );
  }

  int _cardioSeconds(WorkoutPlan plan) {
    return plan.exerciseGroups
        .expand((group) => group.sets)
        .where((set) => set.exercise.modality == ExerciseModality.cardio)
        .fold<int>(0, (sum, set) => sum + (set.durationSeconds ?? 0));
  }
}
