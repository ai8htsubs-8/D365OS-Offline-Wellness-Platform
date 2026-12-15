import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../appearance/providers/appearance_providers.dart';
import '../../config/dependency_providers.dart';
import '../../discipline/providers/discipline_providers.dart';
import '../../exercise/providers/exercise_providers.dart';
import '../../health_engine/providers/health_engine_providers.dart';
import '../../nutrition/providers/nutrition_providers.dart';
import '../../recovery/providers/recovery_providers.dart';
import '../../transformation/providers/transformation_providers.dart';
import '../models/insight_models.dart';
import '../repositories/insight_snapshot_repository.dart';
import '../services/insights_engine_service.dart';

typedef InsightsClock = DateTime Function();

final insightsClockProvider = Provider<InsightsClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final insightSnapshotRepositoryProvider = Provider<InsightSnapshotRepository>(
  (ref) => InsightSnapshotRepository(ref.watch(appDatabaseProvider)),
);

final insightsEngineProvider = Provider<InsightsEngineService>((ref) {
  return InsightsEngineService(
    disciplineRepository: ref.watch(disciplineSnapshotRepositoryProvider),
    recoveryRepository: ref.watch(recoverySnapshotRepositoryProvider),
    appearanceRepository: ref.watch(appearanceSnapshotRepositoryProvider),
    transformationRepository: ref.watch(
      transformationSnapshotRepositoryProvider,
    ),
    nutritionRepository: ref.watch(nutritionEngineRepositoryProvider),
    workoutRepository: ref.watch(workoutSessionRepositoryProvider),
    healthEngineService: ref.watch(healthEngineProvider),
    snapshotRepository: ref.watch(insightSnapshotRepositoryProvider),
  );
});

final insightSnapshotProvider = FutureProvider<InsightSnapshot>((ref) {
  ref.watch(healthChangeTokenProvider);
  ref.watch(appearanceChangeTokenProvider);
  ref.watch(recoveryChangeTokenProvider);
  final now = ref.watch(insightsClockProvider)();
  return ref.watch(insightsEngineProvider).loadTodaySnapshot(today: now);
});

final insightsDashboardProvider = FutureProvider<InsightsDashboardState>((
  ref,
) async {
  final snapshot = await ref.watch(insightSnapshotProvider.future);
  return InsightsDashboardState(
    snapshot: snapshot,
    latestInsights: snapshot.insights.take(4).toList(growable: false),
    topRecommendations: snapshot.recommendations
        .take(4)
        .toList(growable: false),
    warnings: snapshot.warnings.take(4).toList(growable: false),
    trendSummary: snapshot.summary,
  );
});

final class InsightsDashboardState {
  const InsightsDashboardState({
    required this.snapshot,
    required this.latestInsights,
    required this.topRecommendations,
    required this.warnings,
    required this.trendSummary,
  });

  final InsightSnapshot snapshot;
  final List<Insight> latestInsights;
  final List<InsightRecommendation> topRecommendations;
  final List<InsightWarning> warnings;
  final InsightSummary trendSummary;
}
