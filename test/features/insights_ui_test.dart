import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/insights/insights.dart';
import 'package:d365_ritual_os/core/security/app_setup_repository.dart';
import 'package:d365_ritual_os/core/theme/app_theme.dart';
import 'package:d365_ritual_os/features/dashboard/application/execution_dashboard_controller.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/application_shell_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late AppSetupRepository setupRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    setupRepository = AppSetupRepository(
      settingsRepository: AppSettingsRepository(database.requireOpenDatabase()),
    );
    await setupRepository.completeInitialSetup(
      startDate: DateTime.utc(2026, 7, 1),
    );
    await setupRepository.markSessionAuthenticated();
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets('Progress page renders deterministic Insights sections', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 5200));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          d365DatabaseProvider.overrideWithValue(database),
          appSetupRepositoryProvider.overrideWithValue(setupRepository),
          executionDashboardClockProvider.overrideWithValue(
            () => DateTime.utc(2026, 7, 7, 9, 30),
          ),
          insightsClockProvider.overrideWithValue(
            () => DateTime.utc(2026, 7, 7, 9, 30),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const ApplicationShellPage(),
        ),
      ),
    );
    await _pumpUntil(tester, 'Today\'s Mission');

    await tester.tap(find.text('Progress').last);
    await _pumpUntil(tester, 'Core Scores');
    await _pumpUntil(tester, 'Insights');

    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Latest insight'), findsOneWidget);
    expect(find.text('Recommended focus'), findsOneWidget);
    expect(find.text('Trend summary'), findsOneWidget);
    expect(find.text('Attention'), findsOneWidget);
    expect(find.textContaining('chart', findRichText: true), findsNothing);
  });
}

Future<void> _pumpUntil(WidgetTester tester, String text) async {
  for (var i = 0; i < 140; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    if (find.text(text).evaluate().isNotEmpty) {
      return;
    }
  }
}
