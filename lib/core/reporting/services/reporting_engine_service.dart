import '../../database/models/model_helpers.dart';
import '../../insights/models/insight_models.dart';
import '../../visualization/calculators/visualization_calculator.dart';
import '../../visualization/models/visualization_models.dart';
import '../../visualization/services/visualization_engine_service.dart';
import '../models/reporting_models.dart';
import '../repositories/reporting_data_source.dart';
import '../repositories/reporting_repository.dart';
import '../validators/reporting_validator.dart';

typedef ReportingClock = DateTime Function();

final class ReportingEngineService {
  const ReportingEngineService({
    required this.dataSource,
    required this.store,
    required this.visualization,
    this.validator = const ReportingValidator(),
    this.clock = _utcNow,
  });

  final ReportingDataSource dataSource;
  final ReportingStore store;
  final VisualizationEngineService visualization;
  final ReportingValidator validator;
  final ReportingClock clock;

  Future<LocalReport> generate({
    required ReportingPeriod period,
    DateTime? endDate,
  }) async {
    final end = _dateOnly(endDate ?? clock());
    final start = end.subtract(Duration(days: period.days - 1));
    validator.validateRange(period: period, start: start, end: end);
    final startLabel = localDate(start);
    final endLabel = localDate(end);
    final days = await dataSource.loadRange(startLabel, endLabel);
    final scoreDays = days.where((item) => item.hasScores).length;

    final report = LocalReport(
      period: period,
      periodStart: startLabel,
      periodEnd: endLabel,
      generatedAt: clock().toUtc(),
      sampleDays: scoreDays,
      kpis: <VisualizationKpi>[
        _averageKpi(
          label: 'Transformation average',
          values: days.map((item) => item.transformationScore),
        ),
        _averageKpi(
          label: 'Recovery average',
          values: days.map((item) => item.recoveryScore),
        ),
        _averageKpi(
          label: 'Discipline average',
          values: days.map((item) => item.disciplineScore),
        ),
      ],
      trends: <VisualizationTrend>[
        _trend(
          label: 'Transformation trend',
          values: days.map((item) => item.transformationScore),
        ),
        _trend(
          label: 'Recovery trend',
          values: days.map((item) => item.recoveryScore),
        ),
        _trend(
          label: 'Discipline trend',
          values: days.map((item) => item.disciplineScore),
        ),
      ],
      timeline: days
          .where(
            (item) =>
                item.insightMessage != null && item.insightMessage!.isNotEmpty,
          )
          .toList(growable: false)
          .reversed
          .take(4)
          .map(
            (item) => VisualizationTimelineItem(
              title: item.insightTitle ?? 'Insight summary',
              detail: item.insightMessage!,
              severity: _insightSeverity(item.insightSeverity),
              timestampLabel: item.localDate,
              source: 'insights',
            ),
          )
          .toList(growable: false),
    );
    return store.save(report);
  }

  Future<List<LocalReport>> recent({int limit = 12}) {
    return store.listRecent(limit: limit);
  }

  VisualizationKpi _averageKpi({
    required String label,
    required Iterable<double?> values,
  }) {
    final recorded = values.whereType<double>().toList(growable: false);
    final average = _average(recorded);
    return visualization.scoreKpi(
      label: label,
      score: average,
      helper: average == null
          ? 'No recorded snapshots in this period'
          : 'Display average from ${recorded.length} recorded day(s)',
    );
  }

  VisualizationTrend _trend({
    required String label,
    required Iterable<double?> values,
  }) {
    final recorded = values.whereType<double>().toList(growable: false);
    if (recorded.isEmpty) {
      return VisualizationTrend(
        label: label,
        direction: 'Pending',
        summary: 'No recorded snapshots in this period.',
        severity: VisualizationSeverity.neutral,
      );
    }
    final first = recorded.first;
    final last = recorded.last;
    final delta = last - first;
    final direction = delta > 2
        ? 'Rising'
        : delta < -2
        ? 'Falling'
        : 'Steady';
    return VisualizationTrend(
      label: label,
      direction: direction,
      summary: recorded.length == 1
          ? 'One recorded snapshot; trend needs more data.'
          : '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} points '
                'from first to latest recorded snapshot.',
      severity: VisualizationCalculator.severityForScore(last),
      currentValue: last,
      previousValue: first,
    );
  }
}

double? _average(Iterable<double?> values) {
  final recorded = values.whereType<double>().toList(growable: false);
  if (recorded.isEmpty) {
    return null;
  }
  return recorded.reduce((left, right) => left + right) / recorded.length;
}

VisualizationSeverity _insightSeverity(InsightSeverity? severity) {
  return switch (severity) {
    InsightSeverity.info || null => VisualizationSeverity.neutral,
    InsightSeverity.low => VisualizationSeverity.stable,
    InsightSeverity.medium => VisualizationSeverity.caution,
    InsightSeverity.high => VisualizationSeverity.warning,
    InsightSeverity.critical => VisualizationSeverity.critical,
  };
}

DateTime _dateOnly(DateTime value) {
  final utc = value.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day);
}

DateTime _utcNow() => DateTime.now().toUtc();
