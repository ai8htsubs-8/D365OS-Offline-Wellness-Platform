import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../appearance/providers/appearance_providers.dart';
import '../../config/dependency_providers.dart';
import '../../discipline/providers/discipline_providers.dart';
import '../../health_engine/providers/health_engine_providers.dart';
import '../../insights/providers/insights_providers.dart';
import '../../recovery/providers/recovery_providers.dart';
import '../../transformation/providers/transformation_providers.dart';
import '../models/data_integrity_models.dart';
import '../recalculation/data_integrity_recalculation.dart';
import '../repositories/data_integrity_repository.dart';
import '../services/data_integrity_service.dart';

final dataIntegrityClockProvider = Provider<DataIntegrityClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final dataIntegrityRepositoryProvider = Provider<DataIntegrityRepository>(
  (ref) => DataIntegrityRepository(ref.watch(appDatabaseProvider)),
);

final recalculationProvider = Provider<DataIntegrityRecalculationCoordinator>((
  ref,
) {
  return DataIntegrityRecalculationCoordinator(
    onRecalculate: (summary) async {
      if (summary.components.contains('Health')) {
        ref.invalidate(healthSummaryProvider);
        ref.read(healthChangeTokenProvider.notifier).state++;
      }
      if (summary.components.contains('Recovery')) {
        ref.invalidate(recoverySnapshotProvider);
        ref.read(recoveryChangeTokenProvider.notifier).state++;
      }
      if (summary.components.contains('Discipline')) {
        ref.invalidate(disciplineSnapshotProvider);
      }
      if (summary.components.contains('Transformation')) {
        ref.invalidate(transformationSnapshotProvider);
      }
      if (summary.components.contains('Insights')) {
        ref.invalidate(insightSnapshotProvider);
        ref.invalidate(insightsDashboardProvider);
      }
      if (summary.components.contains('Transformation') ||
          summary.components.contains('Insights')) {
        ref.read(appearanceChangeTokenProvider.notifier).state++;
      }
    },
  );
});

final dataIntegrityProvider = Provider<DataIntegrityService>((ref) {
  return DataIntegrityService(
    repository: ref.watch(dataIntegrityRepositoryProvider),
    recalculationCoordinator: ref.watch(recalculationProvider),
    clock: ref.watch(dataIntegrityClockProvider),
  );
});

final historyProvider = FutureProvider<List<HistoryEntry>>((ref) {
  return ref.watch(dataIntegrityProvider).loadHistory();
});

final auditProvider = FutureProvider<List<AuditEntry>>((ref) {
  return ref.watch(dataIntegrityProvider).loadAudit();
});

final integrityCheckProvider = FutureProvider<IntegrityCheck>((ref) {
  return ref.watch(dataIntegrityProvider).runIntegrityCheck();
});
