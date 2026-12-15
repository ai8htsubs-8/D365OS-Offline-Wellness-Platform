import 'package:d365_ritual_os/core/data_integrity/data_integrity.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/review_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Review page renders history, audit, corrections, and issues', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 2800));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          historyProvider.overrideWith((ref) async {
            return const <HistoryEntry>[
              HistoryEntry(
                module: DataIntegrityModule.water,
                entityId: 1,
                localDate: '2026-07-08',
                title: '500 ml water',
                category: 'Water',
                values: <String, Object?>{'amount_ml': 500},
                searchText: 'water 500 ml',
              ),
            ];
          }),
          auditProvider.overrideWith((ref) async {
            return <AuditEntry>[
              AuditEntry(
                action: AuditAction.edit,
                reason: AuditReason.userCorrection,
                module: DataIntegrityModule.water,
                entityId: 1,
                localUser: 'local-user',
                oldValue: '{"amount_ml":250}',
                newValue: '{"amount_ml":500}',
                message: 'Edited water entry',
                timestamp: DateTime.utc(2026, 7, 8, 12),
              ),
            ];
          }),
          integrityCheckProvider.overrideWith((ref) async {
            return IntegrityCheck(
              status: IntegrityStatus.issueFound,
              issues: const <IntegrityIssue>[
                IntegrityIssue(
                  module: DataIntegrityModule.water,
                  entityId: 2,
                  type: IntegrityIssueType.negativeValue,
                  message: 'amount_ml cannot be negative.',
                  localDate: '2026-07-08',
                  field: 'amount_ml',
                  value: -50,
                ),
              ],
              checkedAt: DateTime.utc(2026, 7, 8, 12),
            );
          }),
        ],
        child: const MaterialApp(home: Scaffold(body: ReviewPage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Review your local records'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Corrections'), findsOneWidget);
    expect(find.text('Audit'), findsOneWidget);
    expect(find.text('Integrity'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Date'), findsOneWidget);
    expect(find.text('500 ml water'), findsOneWidget);
    expect(find.text('Edited water entry'), findsOneWidget);
    expect(find.text('amount_ml cannot be negative.'), findsOneWidget);
  });
}
