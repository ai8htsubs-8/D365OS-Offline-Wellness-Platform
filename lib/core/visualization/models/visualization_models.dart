enum VisualizationSeverity {
  success,
  stable,
  caution,
  warning,
  critical,
  neutral,
}

final class VisualizationMetric {
  const VisualizationMetric({
    required this.label,
    required this.value,
    required this.displayValue,
    required this.unit,
    required this.percent,
    required this.severity,
    this.helper,
  });

  final double value;
  final String label;
  final String displayValue;
  final String unit;
  final double percent;
  final VisualizationSeverity severity;
  final String? helper;
}

final class VisualizationCard {
  const VisualizationCard({
    required this.title,
    required this.body,
    required this.severity,
    this.helper,
    this.source,
  });

  final String title;
  final String body;
  final VisualizationSeverity severity;
  final String? helper;
  final String? source;
}

final class VisualizationGauge {
  const VisualizationGauge({
    required this.label,
    required this.score,
    required this.percent,
    required this.severity,
    this.helper,
  });

  final String label;
  final double score;
  final double percent;
  final VisualizationSeverity severity;
  final String? helper;
}

final class VisualizationRing {
  const VisualizationRing({
    required this.label,
    required this.percent,
    required this.valueLabel,
    required this.severity,
    this.helper,
  });

  final String label;
  final double percent;
  final String valueLabel;
  final VisualizationSeverity severity;
  final String? helper;
}

final class VisualizationTrend {
  const VisualizationTrend({
    required this.label,
    required this.direction,
    required this.summary,
    required this.severity,
    this.currentValue,
    this.previousValue,
  });

  final String label;
  final String direction;
  final String summary;
  final VisualizationSeverity severity;
  final double? currentValue;
  final double? previousValue;
}

final class VisualizationTimelineItem {
  const VisualizationTimelineItem({
    required this.title,
    required this.detail,
    required this.severity,
    this.timestampLabel,
    this.source,
  });

  final String title;
  final String detail;
  final VisualizationSeverity severity;
  final String? timestampLabel;
  final String? source;
}

final class VisualizationHeatmapCell {
  const VisualizationHeatmapCell({
    required this.rowLabel,
    required this.columnLabel,
    required this.value,
    required this.percent,
    required this.severity,
  });

  final String rowLabel;
  final String columnLabel;
  final double value;
  final double percent;
  final VisualizationSeverity severity;
}

final class VisualizationKpi {
  const VisualizationKpi({
    required this.label,
    required this.value,
    required this.helper,
    required this.severity,
  });

  final String label;
  final String value;
  final String helper;
  final VisualizationSeverity severity;
}

final class VisualizationState {
  VisualizationState({
    required this.generatedAt,
    List<VisualizationMetric> metrics = const <VisualizationMetric>[],
    List<VisualizationCard> cards = const <VisualizationCard>[],
    List<VisualizationGauge> gauges = const <VisualizationGauge>[],
    List<VisualizationRing> rings = const <VisualizationRing>[],
    List<VisualizationTrend> trends = const <VisualizationTrend>[],
    List<VisualizationTimelineItem> timeline =
        const <VisualizationTimelineItem>[],
    List<VisualizationHeatmapCell> heatmap = const <VisualizationHeatmapCell>[],
    List<VisualizationKpi> kpis = const <VisualizationKpi>[],
  }) : metrics = List<VisualizationMetric>.unmodifiable(metrics),
       cards = List<VisualizationCard>.unmodifiable(cards),
       gauges = List<VisualizationGauge>.unmodifiable(gauges),
       rings = List<VisualizationRing>.unmodifiable(rings),
       trends = List<VisualizationTrend>.unmodifiable(trends),
       timeline = List<VisualizationTimelineItem>.unmodifiable(timeline),
       heatmap = List<VisualizationHeatmapCell>.unmodifiable(heatmap),
       kpis = List<VisualizationKpi>.unmodifiable(kpis);

  final DateTime generatedAt;
  final List<VisualizationMetric> metrics;
  final List<VisualizationCard> cards;
  final List<VisualizationGauge> gauges;
  final List<VisualizationRing> rings;
  final List<VisualizationTrend> trends;
  final List<VisualizationTimelineItem> timeline;
  final List<VisualizationHeatmapCell> heatmap;
  final List<VisualizationKpi> kpis;
}
