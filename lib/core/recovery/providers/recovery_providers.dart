import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../appearance/appearance.dart';
import '../../config/dependency_providers.dart';
import '../../exercise/exercise.dart';
import '../../health_engine/health_engine.dart';
import '../../nutrition/nutrition.dart';
import '../models/recovery_models.dart';
import '../repositories/recovery_snapshot_repository.dart';
import '../services/recovery_engine_service.dart';

typedef RecoveryClock = DateTime Function();

final recoveryClockProvider = Provider<RecoveryClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final recoveryChangeTokenProvider = StateProvider<int>((ref) => 0);

final recoverySnapshotRepositoryProvider = Provider<RecoverySnapshotRepository>(
  (ref) => RecoverySnapshotRepository(ref.watch(appDatabaseProvider)),
);

final recoveryEngineProvider = Provider<RecoveryEngineService>((ref) {
  return RecoveryEngineService(
    planningService: ref.watch(planningProvider),
    healthEngineService: ref.watch(healthEngineProvider),
    nutritionEngineService: ref.watch(nutritionEngineProvider),
    workoutRepository: ref.watch(workoutSessionRepositoryProvider),
    taskRepository: ref.watch(ritualTaskRepositoryProvider),
    snapshotRepository: ref.watch(recoverySnapshotRepositoryProvider),
    appearanceEngineService: ref.watch(appearanceEngineProvider),
  );
});

final recoverySnapshotProvider = FutureProvider<RecoverySnapshot>((ref) {
  ref.watch(recoveryChangeTokenProvider);
  ref.watch(healthChangeTokenProvider);
  ref.watch(appearanceChangeTokenProvider);
  ref.watch(nutritionSummaryProvider);
  ref.watch(todaysWorkoutSessionsProvider);
  final now = ref.watch(recoveryClockProvider)();
  return ref.watch(recoveryEngineProvider).loadTodaySnapshot(today: now);
});

final recoveryDashboardProvider = FutureProvider<RecoveryDashboardState>((
  ref,
) async {
  final snapshot = await ref.watch(recoverySnapshotProvider.future);
  return RecoveryDashboardState(
    snapshot: snapshot,
    guidance: ref.watch(recoveryEngineProvider).planningGuidance(snapshot),
  );
});

final class RecoveryDashboardState {
  const RecoveryDashboardState({
    required this.snapshot,
    required this.guidance,
  });

  final RecoverySnapshot snapshot;
  final RecoveryPlanningGuidance guidance;
}
