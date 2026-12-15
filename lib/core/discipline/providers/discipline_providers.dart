import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/dependency_providers.dart';
import '../../health_engine/providers/health_engine_providers.dart';
import '../../recovery/recovery.dart';
import '../models/discipline_snapshot.dart';
import '../repositories/discipline_snapshot_repository.dart';
import '../services/discipline_engine_service.dart';

typedef DisciplineClock = DateTime Function();

final disciplineClockProvider = Provider<DisciplineClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final disciplineSnapshotRepositoryProvider =
    Provider<DisciplineSnapshotRepository>(
      (ref) => DisciplineSnapshotRepository(ref.watch(appDatabaseProvider)),
    );

final disciplineEngineProvider = Provider<DisciplineEngineService>((ref) {
  return DisciplineEngineService(
    planningService: ref.watch(planningProvider),
    healthEngineService: ref.watch(healthEngineProvider),
    taskRepository: ref.watch(ritualTaskRepositoryProvider),
    snapshotRepository: ref.watch(disciplineSnapshotRepositoryProvider),
    recoveryEngineService: ref.watch(recoveryEngineProvider),
  );
});

final disciplineSnapshotProvider = FutureProvider<DisciplineSnapshot>((ref) {
  ref.watch(healthChangeTokenProvider);
  ref.watch(recoveryChangeTokenProvider);
  final now = ref.watch(disciplineClockProvider)();
  return ref.watch(disciplineEngineProvider).loadTodaySnapshot(today: now);
});

final disciplineDashboardProvider = FutureProvider<DisciplineSnapshot>((ref) {
  return ref.watch(disciplineSnapshotProvider.future);
});
