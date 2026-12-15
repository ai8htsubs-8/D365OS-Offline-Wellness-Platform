import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/dependency_providers.dart';
import '../../discipline/discipline.dart';
import '../../insights/insights.dart';
import '../../recovery/recovery.dart';
import '../../transformation/transformation.dart';
import '../../visualization/visualization.dart';
import '../models/reporting_models.dart';
import '../repositories/reporting_data_source.dart';
import '../repositories/reporting_repository.dart';
import '../services/reporting_engine_service.dart';

final reportingClockProvider = Provider<ReportingClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final reportingStoreProvider = Provider<ReportingStore>(
  (ref) => ReportingRepository(ref.watch(appDatabaseProvider)),
);

final reportingDataSourceProvider = Provider<ReportingDataSource>((ref) {
  return SnapshotReportingDataSource(
    transformationRepository: ref.watch(
      transformationSnapshotRepositoryProvider,
    ),
    recoveryRepository: ref.watch(recoverySnapshotRepositoryProvider),
    disciplineRepository: ref.watch(disciplineSnapshotRepositoryProvider),
    insightRepository: ref.watch(insightSnapshotRepositoryProvider),
  );
});

final reportingEngineProvider = Provider<ReportingEngineService>((ref) {
  return ReportingEngineService(
    dataSource: ref.watch(reportingDataSourceProvider),
    store: ref.watch(reportingStoreProvider),
    visualization: ref.watch(visualizationEngineServiceProvider),
    clock: ref.watch(reportingClockProvider),
  );
});

final reportingReportProvider =
    FutureProvider.family<LocalReport, ReportingPeriod>((ref, period) async {
      await Future.wait<Object>(<Future<Object>>[
        ref.watch(transformationSnapshotProvider.future),
        ref.watch(recoverySnapshotProvider.future),
        ref.watch(disciplineSnapshotProvider.future),
        ref.watch(insightSnapshotProvider.future),
      ]);
      return ref.watch(reportingEngineProvider).generate(period: period);
    });

final recentReportsProvider = FutureProvider<List<LocalReport>>(
  (ref) => ref.watch(reportingEngineProvider).recent(),
);
