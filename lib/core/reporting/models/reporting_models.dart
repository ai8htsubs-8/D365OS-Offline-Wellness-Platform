import 'dart:convert';

import '../../insights/models/insight_models.dart';
import '../../visualization/models/visualization_models.dart';

enum ReportingPeriod {
  sevenDays(days: 7, label: '7 days'),
  thirtyDays(days: 30, label: '30 days');

  const ReportingPeriod({required this.days, required this.label});

  final int days;
  final String label;
}

final class ReportingDay {
  const ReportingDay({
    required this.localDate,
    this.transformationScore,
    this.recoveryScore,
    this.disciplineScore,
    this.insightTitle,
    this.insightMessage,
    this.insightSeverity,
  });

  final String localDate;
  final double? transformationScore;
  final double? recoveryScore;
  final double? disciplineScore;
  final String? insightTitle;
  final String? insightMessage;
  final InsightSeverity? insightSeverity;

  bool get hasScores =>
      transformationScore != null ||
      recoveryScore != null ||
      disciplineScore != null;
}

final class LocalReport {
  LocalReport({
    this.id,
    required this.period,
    required this.periodStart,
    required this.periodEnd,
    required this.generatedAt,
    required this.sampleDays,
    List<VisualizationKpi> kpis = const <VisualizationKpi>[],
    List<VisualizationTrend> trends = const <VisualizationTrend>[],
    List<VisualizationTimelineItem> timeline =
        const <VisualizationTimelineItem>[],
  }) : kpis = List<VisualizationKpi>.unmodifiable(kpis),
       trends = List<VisualizationTrend>.unmodifiable(trends),
       timeline = List<VisualizationTimelineItem>.unmodifiable(timeline);

  final int? id;
  final ReportingPeriod period;
  final String periodStart;
  final String periodEnd;
  final DateTime generatedAt;
  final int sampleDays;
  final List<VisualizationKpi> kpis;
  final List<VisualizationTrend> trends;
  final List<VisualizationTimelineItem> timeline;

  String get title => '${period.label} report';

  LocalReport copyWith({int? id, DateTime? generatedAt}) {
    return LocalReport(
      id: id ?? this.id,
      period: period,
      periodStart: periodStart,
      periodEnd: periodEnd,
      generatedAt: generatedAt ?? this.generatedAt,
      sampleDays: sampleDays,
      kpis: kpis,
      trends: trends,
      timeline: timeline,
    );
  }

  Map<String, Object?> toDatabaseMap() => <String, Object?>{
    'id': id,
    'report_type': period.name,
    'period_start': periodStart,
    'period_end': periodEnd,
    'summary_json': jsonEncode(<String, Object?>{
      'sampleDays': sampleDays,
      'kpis': kpis.map(_kpiToJson).toList(growable: false),
      'trends': trends.map(_trendToJson).toList(growable: false),
      'timeline': timeline.map(_timelineToJson).toList(growable: false),
    }),
    'created_at': generatedAt.toUtc().toIso8601String(),
    'updated_at': generatedAt.toUtc().toIso8601String(),
  };

  factory LocalReport.fromDatabaseMap(Map<String, Object?> map) {
    final summary = _decodeSummary(map['summary_json'] as String?);
    return LocalReport(
      id: map['id'] as int?,
      period: ReportingPeriod.values.firstWhere(
        (item) => item.name == map['report_type'],
        orElse: () => ReportingPeriod.sevenDays,
      ),
      periodStart: map['period_start'] as String? ?? '',
      periodEnd: map['period_end'] as String? ?? '',
      generatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      sampleDays: (summary['sampleDays'] as num?)?.toInt() ?? 0,
      kpis: _decodeList(summary['kpis']).map(_kpiFromJson).toList(),
      trends: _decodeList(summary['trends']).map(_trendFromJson).toList(),
      timeline: _decodeList(
        summary['timeline'],
      ).map(_timelineFromJson).toList(),
    );
  }
}

Map<String, Object?> _kpiToJson(VisualizationKpi value) => <String, Object?>{
  'label': value.label,
  'value': value.value,
  'helper': value.helper,
  'severity': value.severity.name,
};

VisualizationKpi _kpiFromJson(Map<String, Object?> value) => VisualizationKpi(
  label: value['label'] as String? ?? '',
  value: value['value'] as String? ?? 'Pending',
  helper: value['helper'] as String? ?? '',
  severity: _severity(value['severity'] as String?),
);

Map<String, Object?> _trendToJson(VisualizationTrend value) =>
    <String, Object?>{
      'label': value.label,
      'direction': value.direction,
      'summary': value.summary,
      'severity': value.severity.name,
      'currentValue': value.currentValue,
      'previousValue': value.previousValue,
    };

VisualizationTrend _trendFromJson(Map<String, Object?> value) =>
    VisualizationTrend(
      label: value['label'] as String? ?? '',
      direction: value['direction'] as String? ?? 'Pending',
      summary: value['summary'] as String? ?? '',
      severity: _severity(value['severity'] as String?),
      currentValue: (value['currentValue'] as num?)?.toDouble(),
      previousValue: (value['previousValue'] as num?)?.toDouble(),
    );

Map<String, Object?> _timelineToJson(VisualizationTimelineItem value) =>
    <String, Object?>{
      'title': value.title,
      'detail': value.detail,
      'severity': value.severity.name,
      'timestampLabel': value.timestampLabel,
      'source': value.source,
    };

VisualizationTimelineItem _timelineFromJson(Map<String, Object?> value) =>
    VisualizationTimelineItem(
      title: value['title'] as String? ?? '',
      detail: value['detail'] as String? ?? '',
      severity: _severity(value['severity'] as String?),
      timestampLabel: value['timestampLabel'] as String?,
      source: value['source'] as String?,
    );

Map<String, Object?> _decodeSummary(String? value) {
  if (value == null || value.isEmpty) {
    return <String, Object?>{};
  }
  return (jsonDecode(value) as Map<String, dynamic>).cast<String, Object?>();
}

List<Map<String, Object?>> _decodeList(Object? value) {
  if (value is! List<Object?>) {
    return const <Map<String, Object?>>[];
  }
  return value
      .whereType<Map<String, dynamic>>()
      .map((item) => item.cast<String, Object?>())
      .toList(growable: false);
}

VisualizationSeverity _severity(String? value) {
  return VisualizationSeverity.values.firstWhere(
    (item) => item.name == value,
    orElse: () => VisualizationSeverity.neutral,
  );
}
