import 'package:d365_ritual_os/core/visualization/visualization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders visualization widgets in light and dark themes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        darkTheme: ThemeData.dark(useMaterial3: true),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: const <Widget>[
                KpiCard(
                  kpi: VisualizationKpi(
                    label: 'Transformation',
                    value: '84%',
                    helper: 'Overall score',
                    severity: VisualizationSeverity.success,
                  ),
                ),
                ProgressRing(
                  ring: VisualizationRing(
                    label: 'Health',
                    percent: 0.72,
                    valueLabel: '72%',
                    severity: VisualizationSeverity.stable,
                  ),
                ),
                ScoreGauge(
                  gauge: VisualizationGauge(
                    label: 'Recovery score',
                    score: 61,
                    percent: 0.61,
                    severity: VisualizationSeverity.caution,
                  ),
                ),
                TrendSummaryCard(
                  trend: VisualizationTrend(
                    label: 'Momentum',
                    direction: 'Rising',
                    summary: 'Momentum is improving.',
                    severity: VisualizationSeverity.stable,
                  ),
                ),
                TimelinePreview(
                  items: <VisualizationTimelineItem>[
                    VisualizationTimelineItem(
                      title: 'Focus hydration',
                      detail: 'Close the hydration gap before training.',
                      severity: VisualizationSeverity.caution,
                    ),
                  ],
                ),
                SeverityBadge(severity: VisualizationSeverity.warning),
                MetricTile(
                  metric: VisualizationMetric(
                    label: 'Steps',
                    value: 7200,
                    displayValue: '7,200',
                    unit: 'steps',
                    percent: 0.9,
                    severity: VisualizationSeverity.success,
                  ),
                ),
                InsightTile(
                  card: VisualizationCard(
                    title: 'Latest Insight',
                    body: 'Hydration is the current bottleneck.',
                    severity: VisualizationSeverity.caution,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Transformation'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Recovery score'), findsOneWidget);
    expect(find.text('Momentum'), findsOneWidget);
    expect(find.text('Focus hydration'), findsOneWidget);
    expect(find.text('Warning'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('Latest Insight'), findsOneWidget);
  });
}
