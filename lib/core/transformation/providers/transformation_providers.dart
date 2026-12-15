import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../appearance/appearance.dart';
import '../../config/dependency_providers.dart';
import '../../discipline/discipline.dart';
import '../../exercise/exercise.dart';
import '../../health_engine/health_engine.dart';
import '../../nutrition/nutrition.dart';
import '../../recovery/recovery.dart';
import '../models/transformation_models.dart';
import '../repositories/transformation_snapshot_repository.dart';
import '../services/transformation_engine_service.dart';

typedef TransformationClock = DateTime Function();

final transformationClockProvider = Provider<TransformationClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final transformationSnapshotRepositoryProvider =
    Provider<TransformationSnapshotRepository>(
      (ref) => TransformationSnapshotRepository(ref.watch(appDatabaseProvider)),
    );

final transformationEngineProvider = Provider<TransformationEngineService>((
  ref,
) {
  return TransformationEngineService(
    planningService: ref.watch(planningProvider),
    disciplineEngineService: ref.watch(disciplineEngineProvider),
    healthEngineService: ref.watch(healthEngineProvider),
    nutritionEngineService: ref.watch(nutritionEngineProvider),
    workoutRepository: ref.watch(workoutSessionRepositoryProvider),
    snapshotRepository: ref.watch(transformationSnapshotRepositoryProvider),
    appearanceEngineService: ref.watch(appearanceEngineProvider),
    recoveryEngineService: ref.watch(recoveryEngineProvider),
  );
});

final transformationSnapshotProvider = FutureProvider<TransformationSnapshot>((
  ref,
) {
  ref.watch(healthChangeTokenProvider);
  ref.watch(appearanceChangeTokenProvider);
  ref.watch(recoveryChangeTokenProvider);
  ref.watch(nutritionSummaryProvider);
  ref.watch(todaysWorkoutSessionsProvider);
  final now = ref.watch(transformationClockProvider)();
  return ref.watch(transformationEngineProvider).loadTodaySnapshot(today: now);
});

final transformationDashboardProvider = FutureProvider<TransformationSnapshot>((
  ref,
) {
  return ref.watch(transformationSnapshotProvider.future);
});
