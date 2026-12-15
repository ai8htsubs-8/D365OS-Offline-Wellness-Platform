import '../models/exercise_models.dart';

final class WorkoutValidator {
  const WorkoutValidator();

  void plan(WorkoutPlan plan) {
    if (plan.identifier.trim().isEmpty) {
      throw ArgumentError('Workout plan identifier is required');
    }
    if (plan.title.trim().isEmpty) {
      throw ArgumentError('Workout plan title is required');
    }
    if (plan.exerciseGroups.isEmpty) {
      throw ArgumentError('Workout plan needs at least one group');
    }
    if (plan.estimatedDurationMinutes <= 0) {
      throw ArgumentError('Workout duration must be positive');
    }
  }

  void canStart(WorkoutSession session) {
    if (session.status != WorkoutSessionStatus.planned) {
      throw StateError('Only planned workouts can be started');
    }
  }

  void canFinish(WorkoutSession session) {
    if (session.status == WorkoutSessionStatus.completed) {
      throw StateError('Workout is already complete');
    }
  }
}
