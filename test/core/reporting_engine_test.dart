import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/insights/insights.dart';
import 'package:d365_ritual_os/core/reporting/reporting.dart';
import 'package:d365_ritual_os/core/visualization/visualization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('generates a bounded report from existing score snapshots', () async {
    final source = _MemoryDataSource(<ReportingDay>[
      const ReportingDay(
        localDate: '2026-07-02',
        transformationScore: 70,
        recoveryScore: 60,
        disciplineScore: 75,
      ),
      const ReportingDay(
        localDate: '2026-07-08',
        transformationScore: 90,
        recoveryScore: 72,
        disciplineScore: 81,
        insightTitle: 'Consistency',
        insightMessage: 'Consistency improved across the period.',
        insightSeverity: InsightSeverity.low,
      ),
    ]);
    final store = _MemoryStore();
    final service = ReportingEngineService(
      dataSource: source,
      store: store,
      visualization: const VisualizationEngineService(),
      clock: () => DateTime.utc(2026, 7, 8, 12),
    );

    final report = await service.generate(period: ReportingPeriod.sevenDays);

    expect(source.startDate, '2026-07-02');
    expect(source.endDate, '2026-07-08');
    expect(report.sampleDays, 2);
    expect(report.kpis.first.value, '80%');
    expect(report.trends.first.direction, 'Rising');
    expect(report.timeline.single.title, 'Consistency');
    expect(store.saved, same(report));
  });

  test(
    'returns pending display models when a period has no snapshots',
    () async {
      final service = ReportingEngineService(
        dataSource: _MemoryDataSource(const <ReportingDay>[]),
        store: _MemoryStore(),
        visualization: const VisualizationEngineService(),
        clock: () => DateTime.utc(2026, 7, 8),
      );

      final report = await service.generate(period: ReportingPeriod.thirtyDays);

      expect(report.periodStart, '2026-06-09');
      expect(report.sampleDays, 0);
      expect(report.kpis.every((item) => item.value == 'Pending'), isTrue);
      expect(
        report.trends.every((item) => item.direction == 'Pending'),
        isTrue,
      );
    },
  );

  group('report persistence', () {
    late D365Database database;

    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      database = D365Database.inMemory(factory: databaseFactoryFfi);
      await database.open();
    });

    tearDown(() => database.close());

    test('upserts the same period and bounds retained reports', () async {
      final repository = ReportingRepository(
        database.requireOpenDatabase(),
        retentionPerPeriod: 2,
      );
      final first = await repository.save(_report('2026-07-01'));
      final updated = await repository.save(_report('2026-07-01'));
      await repository.save(_report('2026-07-02'));
      await repository.save(_report('2026-07-03'));

      final recent = await repository.listRecent(limit: 12);
      expect(updated.id, first.id);
      expect(recent, hasLength(2));
      expect(recent.map((item) => item.periodEnd), <String>[
        '2026-07-03',
        '2026-07-02',
      ]);
      expect(recent.first.kpis.single.label, 'Transformation average');
    });
  });
}

LocalReport _report(String endDate) {
  final end = DateTime.parse(endDate);
  final start = end.subtract(const Duration(days: 6));
  String dateLabel(DateTime value) => value.toIso8601String().split('T').first;
  return LocalReport(
    period: ReportingPeriod.sevenDays,
    periodStart: dateLabel(start),
    periodEnd: endDate,
    generatedAt: DateTime.utc(2026, 7, 8),
    sampleDays: 1,
    kpis: const <VisualizationKpi>[
      VisualizationKpi(
        label: 'Transformation average',
        value: '80%',
        helper: 'One day',
        severity: VisualizationSeverity.stable,
      ),
    ],
  );
}

final class _MemoryDataSource implements ReportingDataSource {
  _MemoryDataSource(this.days);

  final List<ReportingDay> days;
  String? startDate;
  String? endDate;

  @override
  Future<List<ReportingDay>> loadRange(String startDate, String endDate) async {
    this.startDate = startDate;
    this.endDate = endDate;
    return days;
  }
}

final class _MemoryStore implements ReportingStore {
  LocalReport? saved;

  @override
  Future<List<LocalReport>> listRecent({int limit = 12}) async {
    return saved == null ? const <LocalReport>[] : <LocalReport>[saved!];
  }

  @override
  Future<LocalReport> save(LocalReport report) async {
    saved = report;
    return report;
  }
}
