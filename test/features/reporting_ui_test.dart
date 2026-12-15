import 'package:d365_ritual_os/core/reporting/reporting.dart';
import 'package:d365_ritual_os/core/visualization/visualization.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/reports_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('reports surface renders bounded local report sections', (
    tester,
  ) async {
    final report = LocalReport(
      period: ReportingPeriod.sevenDays,
      periodStart: '2026-07-02',
      periodEnd: '2026-07-08',
      generatedAt: DateTime.utc(2026, 7, 8),
      sampleDays: 7,
      kpis: const <VisualizationKpi>[
        VisualizationKpi(
          label: 'Transformation average',
          value: '82%',
          helper: 'Display average from 7 recorded day(s)',
          severity: VisualizationSeverity.stable,
        ),
      ],
      trends: const <VisualizationTrend>[
        VisualizationTrend(
          label: 'Transformation trend',
          direction: 'Rising',
          summary: '+4.0 points from first to latest recorded snapshot.',
          severity: VisualizationSeverity.stable,
        ),
      ],
      timeline: const <VisualizationTimelineItem>[
        VisualizationTimelineItem(
          title: 'Consistency',
          detail: 'Consistency improved across the period.',
          severity: VisualizationSeverity.stable,
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          reportingReportProvider(
            ReportingPeriod.sevenDays,
          ).overrideWith((ref) async => report),
        ],
        child: const MaterialApp(home: Scaffold(body: ReportsContent())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Local Reporting Engine'), findsOneWidget);
    expect(find.text('7 days report'), findsOneWidget);
    expect(find.text('Period averages'), findsOneWidget);
    expect(find.text('Transformation average'), findsOneWidget);
    expect(find.text('Recorded trends'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('Insight timeline'), findsOneWidget);
    expect(
      find.text('Consistency improved across the period.'),
      findsOneWidget,
    );
  });
}
