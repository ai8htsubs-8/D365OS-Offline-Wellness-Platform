import '../models/data_integrity_models.dart';

typedef DataIntegrityRecalculationCallback =
    Future<void> Function(RecalculationSummary summary);

final class DataIntegrityRecalculationCoordinator {
  const DataIntegrityRecalculationCoordinator({this.onRecalculate});

  final DataIntegrityRecalculationCallback? onRecalculate;

  Future<RecalculationSummary> recalculate({
    required DataIntegrityModule module,
    required String localDate,
    required String reason,
    required DateTime triggeredAt,
  }) async {
    final summary = RecalculationSummary(
      localDate: localDate,
      components: _componentsFor(module),
      reason: reason,
      triggeredAt: triggeredAt,
    );
    if (summary.hasAffectedComponents) {
      await onRecalculate?.call(summary);
    }
    return summary;
  }

  List<String> _componentsFor(DataIntegrityModule module) {
    return switch (module) {
      DataIntegrityModule.water ||
      DataIntegrityModule.sleep ||
      DataIntegrityModule.steps ||
      DataIntegrityModule.smoking ||
      DataIntegrityModule.measurements ||
      DataIntegrityModule.vitals ||
      DataIntegrityModule.nutrition ||
      DataIntegrityModule.workoutSessions => const <String>[
        'Health',
        'Recovery',
        'Discipline',
        'Transformation',
        'Insights',
      ],
      DataIntegrityModule.appearanceRoutines => const <String>[
        'Recovery',
        'Discipline',
        'Transformation',
        'Insights',
      ],
      DataIntegrityModule.recoveryEntries => const <String>[
        'Recovery',
        'Discipline',
        'Transformation',
        'Insights',
      ],
    };
  }
}
