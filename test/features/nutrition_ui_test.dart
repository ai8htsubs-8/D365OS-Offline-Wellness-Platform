import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/security/app_setup_repository.dart';
import 'package:d365_ritual_os/core/theme/app_theme.dart';
import 'package:d365_ritual_os/features/dashboard/application/execution_dashboard_controller.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/nutrition_page.dart';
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

  testWidgets('Nutrition tab renders operational Nutrition Engine sections', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 2600));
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
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const Scaffold(body: NutritionPage()),
        ),
      ),
    );
    await _pumpFrames(tester);

    expect(find.text('Today\'s Nutrition'), findsWidgets);
    expect(find.text('Meals'), findsWidgets);
    expect(find.text('Today\'s Targets'), findsWidgets);
    expect(find.text('Nutrition Score'), findsWidgets);
    expect(find.text('Recommendations'), findsWidgets);
    expect(find.text('Warnings'), findsWidgets);
    expect(find.text('Meal Log'), findsWidgets);
    expect(find.text('Quick Add'), findsWidgets);
    expect(find.text('Eggs'), findsWidgets);
    expect(find.text('Protein Shake'), findsWidgets);
    expect(find.textContaining('chart', findRichText: true), findsNothing);
  });
}

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var index = 0; index < 20; index++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    if (find.text('Today\'s Nutrition').evaluate().isNotEmpty ||
        find.text('Today\'s Mission').evaluate().isNotEmpty ||
        find.text('Something needs attention').evaluate().isNotEmpty) {
      return;
    }
  }
}
