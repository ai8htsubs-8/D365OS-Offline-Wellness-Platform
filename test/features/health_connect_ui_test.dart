import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/health_connect/health_connect.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/health_connect_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Health Connect card shows local sync status and source', (
    tester,
  ) async {
    final syncedAt = DateTime.utc(2026, 7, 18, 12);
    final status = HealthConnectStatus(
      enabled: true,
      availability: HealthConnectAvailability.available,
      permissionGranted: true,
      lastRun: HealthConnectSyncRun(
        startedAt: syncedAt.subtract(const Duration(seconds: 2)),
        completedAt: syncedAt,
        state: HealthConnectSyncState.success,
        fetchedCount: 12,
        insertedCount: 10,
        updatedCount: 2,
        sourceCount: 1,
        message: 'Health Connect records imported locally.',
      ),
      sourceNames: const <String>['Urban Lyf companion'],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          healthConnectStatusProvider.overrideWith((ref) async => status),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: HealthConnectCard()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Health Connect'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);
    expect(find.textContaining('12 fetched, 10 new'), findsOneWidget);
    expect(find.text('Data sources: Urban Lyf companion'), findsOneWidget);
    expect(find.textContaining('Manual D365OS entries'), findsOneWidget);
  });
}
