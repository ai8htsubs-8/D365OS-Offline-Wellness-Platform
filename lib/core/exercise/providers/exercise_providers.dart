import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/dependency_providers.dart';
import '../../health_engine/providers/health_engine_providers.dart';
import '../models/exercise_models.dart';
import '../repositories/workout_session_repository.dart';
import '../services/workout_engine_service.dart';

typedef ExerciseClock = DateTime Function();

final exerciseClockProvider = Provider<ExerciseClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final workoutSessionRepositoryProvider = Provider<WorkoutSessionRepository>(
  (ref) => WorkoutSessionRepository(ref.watch(appDatabaseProvider)),
);

final workoutEngineProvider = Provider<WorkoutEngineService>((ref) {
  return WorkoutEngineService(
    planningService: ref.watch(planningProvider),
    healthEngineService: ref.watch(healthEngineProvider),
    taskRepository: ref.watch(ritualTaskRepositoryProvider),
    workoutRepository: ref.watch(workoutSessionRepositoryProvider),
    profileRepository: ref.watch(userProfileRepositoryProvider),
    personalization: ref.watch(personalizationEngineProvider),
  );
});

final todaysWorkoutProvider = FutureProvider<WorkoutPlan>((ref) {
  final now = ref.watch(exerciseClockProvider)();
  return ref.watch(workoutEngineProvider).generateTodaysWorkout(today: now);
});

final todaysWorkoutSessionsProvider = FutureProvider<List<WorkoutSession>>((
  ref,
) async {
  final now = ref.watch(exerciseClockProvider)();
  final date =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  return ref.watch(workoutSessionRepositoryProvider).getSessionsByDate(date);
});

final workoutPageControllerProvider = Provider<WorkoutPageController>(
  (ref) => WorkoutPageController(ref),
);

final class WorkoutPageController {
  const WorkoutPageController(this.ref);

  final Ref ref;

  Future<WorkoutSession> completeToday() async {
    final now = ref.read(exerciseClockProvider)();
    final plan = await ref.read(todaysWorkoutProvider.future);
    final date =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final service = ref.read(workoutEngineProvider);
    final session = await service.createSession(
      plan: plan,
      scheduledDate: date,
    );
    final started = await service.startSession(
      sessionId: session.id!,
      startedAt: now.subtract(Duration(minutes: plan.estimatedDurationMinutes)),
    );
    final completed = await service.finishSession(
      sessionId: started.id!,
      finishedAt: now,
    );
    ref.invalidate(todaysWorkoutSessionsProvider);
    ref.invalidate(healthSummaryProvider);
    ref.invalidate(executionPlanProvider);
    return completed;
  }
}
