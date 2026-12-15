import 'package:d365_ritual_os/core/appearance/appearance.dart';
import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/recovery/recovery.dart';
import 'package:d365_ritual_os/core/security/app_setup_repository.dart';
import 'package:d365_ritual_os/core/theme/app_theme.dart';
import 'package:d365_ritual_os/features/dashboard/application/execution_dashboard_controller.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/recovery_page.dart';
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

  testWidgets(
    'Recovery tab renders score, factors, warnings, and next action',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 2800));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            d365DatabaseProvider.overrideWithValue(database),
            appSetupRepositoryProvider.overrideWithValue(setupRepository),
            executionDashboardClockProvider.overrideWithValue(
              () => DateTime.utc(2026, 7, 6, 9, 30),
            ),
            healthEngineClockProvider.overrideWithValue(
              () => DateTime.utc(2026, 7, 6, 9, 30),
            ),
            nutritionEngineClockProvider.overrideWithValue(
              () => DateTime.utc(2026, 7, 6, 9, 30),
            ),
            appearanceClockProvider.overrideWithValue(
              () => DateTime.utc(2026, 7, 6, 9, 30),
            ),
            recoveryClockProvider.overrideWithValue(
              () => DateTime.utc(2026, 7, 6, 9, 30),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            home: const Scaffold(body: RecoveryPage()),
          ),
        ),
      );
      await _pumpFrames(tester);

      expect(find.text('Recovery Score'), findsWidgets);
      expect(find.text('Readiness'), findsWidgets);
      expect(find.text('Recovery Factors'), findsWidgets);
      expect(find.text('Warnings'), findsWidgets);
      expect(find.text('Recommendations'), findsWidgets);
      expect(find.text('Recovery Trend'), findsWidgets);
      expect(find.text('Next Recovery Action'), findsWidgets);
      expect(find.textContaining('chart', findRichText: true), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsWidgets);
    },
  );
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 24; index++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    if (find.text('Recovery Score').evaluate().isNotEmpty ||
        find.text('Today\'s Mission').evaluate().isNotEmpty ||
        find.text('Something needs attention').evaluate().isNotEmpty) {
      return;
    }
  }
}
