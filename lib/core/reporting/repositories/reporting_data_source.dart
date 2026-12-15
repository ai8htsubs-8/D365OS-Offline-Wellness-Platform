import '../../discipline/repositories/discipline_snapshot_repository.dart';
import '../../insights/models/insight_models.dart';
import '../../insights/repositories/insight_snapshot_repository.dart';
import '../../recovery/repositories/recovery_snapshot_repository.dart';
import '../../transformation/repositories/transformation_snapshot_repository.dart';
import '../models/reporting_models.dart';

abstract interface class ReportingDataSource {
  Future<List<ReportingDay>> loadRange(String startDate, String endDate);
}

final class SnapshotReportingDataSource implements ReportingDataSource {
  const SnapshotReportingDataSource({
    required this.transformationRepository,
    required this.recoveryRepository,
    required this.disciplineRepository,
    required this.insightRepository,
  });

  final TransformationSnapshotRepository transformationRepository;
  final RecoverySnapshotRepository recoveryRepository;
  final DisciplineSnapshotRepository disciplineRepository;
  final InsightSnapshotRepository insightRepository;

  @override
  Future<List<ReportingDay>> loadRange(String startDate, String endDate) async {
    final transformations = await transformationRepository.getRange(
      startDate,
      endDate,
    );
    final recoveries = await recoveryRepository.getRange(startDate, endDate);
    final disciplines = await disciplineRepository.getRange(startDate, endDate);
    final insights = await insightRepository.getRange(startDate, endDate);

    final days = <String, _ReportingDayBuilder>{};
    for (final snapshot in transformations) {
      days
          .putIfAbsent(snapshot.date, () => _ReportingDayBuilder(snapshot.date))
          .transformationScore = snapshot
          .overallTransformationScore;
    }
    for (final snapshot in recoveries) {
      days
              .putIfAbsent(
                snapshot.localDate,
                () => _ReportingDayBuilder(snapshot.localDate),
              )
              .recoveryScore =
          snapshot.score.overall;
    }
    for (final snapshot in disciplines) {
      days
          .putIfAbsent(snapshot.date, () => _ReportingDayBuilder(snapshot.date))
          .disciplineScore = snapshot
          .overallScore;
    }
    for (final snapshot in insights) {
      final insight = snapshot.insights.isEmpty
          ? null
          : snapshot.insights.first;
      final builder = days.putIfAbsent(
        snapshot.localDate,
        () => _ReportingDayBuilder(snapshot.localDate),
      );
      builder.insightTitle = insight?.title;
      builder.insightMessage = insight?.message ?? snapshot.summary.message;
      builder.insightSeverity = insight?.severity ?? snapshot.topSeverity;
    }

    final sorted = days.values.toList()
      ..sort((left, right) => left.localDate.compareTo(right.localDate));
    return sorted.map((item) => item.build()).toList(growable: false);
  }
}

final class _ReportingDayBuilder {
  _ReportingDayBuilder(this.localDate);

  final String localDate;
  double? transformationScore;
  double? recoveryScore;
  double? disciplineScore;
  String? insightTitle;
  String? insightMessage;
  InsightSeverity? insightSeverity;

  ReportingDay build() => ReportingDay(
    localDate: localDate,
    transformationScore: transformationScore,
    recoveryScore: recoveryScore,
    disciplineScore: disciplineScore,
    insightTitle: insightTitle,
    insightMessage: insightMessage,
    insightSeverity: insightSeverity,
  );
}
