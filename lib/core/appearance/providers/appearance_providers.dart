import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/dependency_providers.dart';
import '../../database/repositories/progress_photo_repository.dart';
import '../../health_engine/providers/health_engine_providers.dart';
import '../models/appearance_models.dart';
import '../repositories/appearance_progress_photo_repository.dart';
import '../repositories/appearance_routine_log_repository.dart';
import '../repositories/appearance_snapshot_repository.dart';
import '../services/appearance_engine_service.dart';

typedef AppearanceClock = DateTime Function();

final appearanceClockProvider = Provider<AppearanceClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final appearanceChangeTokenProvider = StateProvider<int>((ref) => 0);

final appearanceRoutineLogRepositoryProvider =
    Provider<AppearanceRoutineLogRepository>(
      (ref) => AppearanceRoutineLogRepository(ref.watch(appDatabaseProvider)),
    );

final appearanceSnapshotRepositoryProvider =
    Provider<AppearanceSnapshotRepository>(
      (ref) => AppearanceSnapshotRepository(ref.watch(appDatabaseProvider)),
    );

final appearanceProgressPhotoRepositoryProvider =
    Provider<AppearanceProgressPhotoRepository>(
      (ref) => AppearanceProgressPhotoRepository(
        ProgressPhotoRepository(ref.watch(appDatabaseProvider)),
      ),
    );

final appearanceEngineProvider = Provider<AppearanceEngineService>((ref) {
  return AppearanceEngineService(
    snapshotRepository: ref.watch(appearanceSnapshotRepositoryProvider),
    routineLogRepository: ref.watch(appearanceRoutineLogRepositoryProvider),
    photoRepository: ref.watch(appearanceProgressPhotoRepositoryProvider),
    profileRepository: ref.watch(userProfileRepositoryProvider),
  );
});

final appearanceSnapshotProvider = FutureProvider<AppearanceSnapshot>((ref) {
  ref.watch(appearanceChangeTokenProvider);
  ref.watch(healthChangeTokenProvider);
  final now = ref.watch(appearanceClockProvider)();
  return ref.watch(appearanceEngineProvider).loadTodaySnapshot(today: now);
});

final appearanceDashboardProvider = FutureProvider<AppearanceDashboardState>((
  ref,
) async {
  final snapshot = await ref.watch(appearanceSnapshotProvider.future);
  final tasks = await ref
      .watch(appearanceEngineProvider)
      .planningTasksForDate(localDate: snapshot.localDate);
  return AppearanceDashboardState(snapshot: snapshot, tasks: tasks);
});

final appearanceControllerProvider = Provider<AppearanceController>(
  (ref) => AppearanceController(ref),
);

final class AppearanceDashboardState {
  const AppearanceDashboardState({required this.snapshot, required this.tasks});

  final AppearanceSnapshot snapshot;
  final List<AppearanceTask> tasks;
}

final class AppearanceController {
  const AppearanceController(this.ref);

  final Ref ref;

  Future<void> completeRoutine({
    required AppearanceCategory category,
    required String action,
  }) async {
    final date = _localDate(ref.read(appearanceClockProvider)());
    await ref
        .read(appearanceEngineProvider)
        .completeRoutine(localDate: date, category: category, action: action);
    _invalidate();
  }

  Future<void> recordBuzzCut() async {
    final date = _localDate(ref.read(appearanceClockProvider)());
    await ref.read(appearanceEngineProvider).recordBuzzCut(localDate: date);
    _invalidate();
  }

  Future<void> saveProgressPhoto({
    required AppearancePhotoType photoType,
    required String filePath,
  }) async {
    final date = _localDate(ref.read(appearanceClockProvider)());
    await ref
        .read(appearanceEngineProvider)
        .saveProgressPhoto(
          localDate: date,
          photoType: photoType,
          filePath: filePath,
        );
    _invalidate();
  }

  Future<void> replaceProgressPhoto({
    required int id,
    required String filePath,
  }) async {
    await ref
        .read(appearanceEngineProvider)
        .replaceProgressPhoto(id: id, filePath: filePath);
    _invalidate();
  }

  Future<void> deleteProgressPhoto(int id) async {
    await ref.read(appearanceEngineProvider).deleteProgressPhoto(id);
    _invalidate();
  }

  void _invalidate() {
    ref.invalidate(appearanceDashboardProvider);
    ref.invalidate(appearanceSnapshotProvider);
    ref.read(appearanceChangeTokenProvider.notifier).state++;
    ref.read(healthChangeTokenProvider.notifier).state++;
  }
}

String _localDate(DateTime value) {
  final utc = DateTime.utc(value.year, value.month, value.day);
  return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
}
