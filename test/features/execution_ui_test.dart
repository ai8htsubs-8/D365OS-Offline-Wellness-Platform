import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/recovery/recovery.dart';
import 'package:d365_ritual_os/core/security/app_setup_repository.dart';
import 'package:d365_ritual_os/core/theme/app_theme.dart';
import 'package:d365_ritual_os/features/dashboard/application/execution_dashboard_controller.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/application_shell_page.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/spatial_glass_home_page.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/widgets/ivory_executive_widgets.dart';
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
      settingsRepository: refSettingsRepository(database),
    );
    await setupRepository.completeInitialSetup(
      startDate: DateTime.utc(2026, 7, 1),
    );
    await setupRepository.markSessionAuthenticated();
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets('home prioritizes the mission and critical execution work', (
    tester,
  ) async {
    await pumpExecutionShell(tester, database, setupRepository);

    expect(find.byType(SpatialGlassNavigationBar), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Plan'), findsWidgets);
    expect(find.text('Health'), findsWidgets);
    expect(find.text('Progress'), findsWidgets);
    expect(find.text('More'), findsWidgets);
    expect(find.textContaining('Good '), findsOneWidget);
    expect(find.text("TODAY'S MISSION"), findsOneWidget);
    expect(find.text('DO THIS NOW', skipOffstage: false), findsOneWidget);
    expect(find.byType(PrivateOfflineBadge), findsOneWidget);
    expect(find.byType(D365Logo), findsWidgets);
    expect(find.text('Consistency Day'), findsWidgets);
    expect(find.text('Protect the core daily standards.'), findsOneWidget);
    expect(find.text('Routine List'), findsNothing);
    expect(find.text('Full Task List'), findsNothing);

    await tester.scrollUntilVisible(
      find.text("TODAY'S STATUS"),
      240,
      scrollable: findScrollable('spatial-glass-home'),
    );
    expect(find.text("TODAY'S STATUS"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text("TODAY'S COMMITMENTS"),
      240,
      scrollable: findScrollable('spatial-glass-home'),
    );
    expect(find.text("TODAY'S COMMITMENTS"), findsOneWidget);
    expect(find.text("TODAY'S COMMITMENTS"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('View full plan'),
      320,
      scrollable: findScrollable('spatial-glass-home'),
    );
    await tester.drag(
      findScrollable('spatial-glass-home'),
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'View full plan'));
    await pumpDashboardFrames(tester, targetText: 'Journey Overview');

    expect(find.text('Journey Overview'), findsOneWidget);
    expect(find.text('Mission Details'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Execution Plan'),
      240,
      scrollable: findScrollable('plan-page'),
    );
    expect(find.text('Execution Plan'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('header chevron opens the existing full plan tab', (
    tester,
  ) async {
    await pumpExecutionShell(tester, database, setupRepository);

    expect(find.byTooltip('Open full plan'), findsOneWidget);
    await tester.tap(find.byTooltip('Open full plan'));
    await pumpDashboardFrames(tester, targetText: 'Journey Overview');

    expect(find.text('Journey Overview'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('phase metadata keeps long names visible at supported scales', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    for (final scale in <double>[1.0, 1.3, 2.0]) {
      for (final phase in <String>[
        'Foundation Reset',
        'Strength & Fat Loss',
        'Performance Upgrade',
        'Maintenance & Identity',
      ]) {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: MaterialApp(
              theme: AppTheme.light,
              home: Scaffold(
                body: D365HeaderMetadata(
                  dateLabel: 'Sun, 19 Jul',
                  day: '002',
                  phaseTitle: phase,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final phaseText = tester.widget<Text>(find.text(phase));
        expect(phaseText.overflow, isNot(equals(TextOverflow.ellipsis)));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('attention strip stays compact and Review remains actionable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    var reviewed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AttentionStrip(
            message: 'No health data entered.',
            onAction: () => reviewed = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(AttentionStrip)).height, lessThan(80));
    expect(find.byTooltip('Review'), findsNothing);
    await tester.tap(find.text('Review'));
    expect(reviewed, isTrue);
    expect(find.text('No health data entered.'), findsOneWidget);
  });

  testWidgets(
    'bottom navigation preserves shell state across execution pages',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 2800));
      addTearDown(() async => tester.binding.setSurfaceSize(null));
      await pumpExecutionShell(tester, database, setupRepository);

      await tester.tap(findNavigationDestination('Plan'));
      await pumpDashboardFrames(tester, targetText: 'Mission Details');
      expect(find.text('Mission Details'), findsOneWidget);
      expect(find.text('Execution Plan'), findsOneWidget);
      expect(find.text('Routine List'), findsOneWidget);
      expect(find.text('Full Task List'), findsOneWidget);

      await tester.tap(findNavigationDestination('Health'));
      await pumpDashboardFrames(tester, targetText: 'Health Summary');
      expect(find.text('Health Summary'), findsOneWidget);
      expect(find.text('Movement'), findsWidgets);
      expect(find.text('Hydration'), findsWidgets);
      expect(find.text('Sleep'), findsWidgets);
      expect(find.text('Smoking'), findsWidgets);
      expect(find.text('Vitals'), findsWidgets);
      expect(find.text('Measurements'), findsWidgets);
      expect(find.text('Nutrition'), findsWidgets);
      expect(find.text('Recovery'), findsWidgets);

      await tester.tap(findNavigationDestination('Progress'));
      await pumpDashboardFrames(tester, targetText: 'Core Scores');
      expect(find.text('Transformation'), findsWidgets);
      expect(find.text('Discipline'), findsWidgets);
      expect(find.text('Recovery'), findsWidgets);
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('Reports'), findsOneWidget);

      await tester.tap(findNavigationDestination('More'));
      await tester.pump();
      for (final label in <String>[
        'Workout',
        'Nutrition',
        'Appearance',
        'Recovery',
        'Reports',
        'Review',
        'Notifications',
        'Settings',
        'Future',
        'Health Connect Status',
        'About',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      await tester.tap(findNavigationDestination('Home'));
      await pumpDashboardFrames(tester, targetText: 'Consistency Day');
      expect(find.text('Consistency Day'), findsWidgets);
    },
  );

  testWidgets('approved D365OS logo asset loads with accessible semantics', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: Center(child: D365Logo(size: 64))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('D365OS logo'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pixel 9 Home hierarchy fits the initial viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(432, 860));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await pumpExecutionShell(tester, database, setupRepository);

    expect(find.byType(SpatialGlassNavigationBar), findsOneWidget);
    expect(find.text("TODAY'S COMMITMENTS"), findsOneWidget);
    expect(find.text('No health data entered.'), findsOneWidget);
    expect(find.text("TODAY'S STATUS"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home remains usable at 130 and 200 percent text scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    for (final scale in <double>[1.3, 2.0]) {
      await pumpExecutionShell(
        tester,
        database,
        setupRepository,
        textScale: scale,
      );
      expect(find.byType(SpatialGlassNavigationBar), findsOneWidget);
      expect(find.text('DO THIS NOW', skipOffstage: false), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}

Finder findNavigationDestination(String label) => find.text(label).last;

Finder findScrollable(String pageKey) {
  return find.descendant(
    of: find.byKey(PageStorageKey<String>(pageKey)),
    matching: find.byType(Scrollable),
  );
}

AppSettingsRepository refSettingsRepository(D365Database database) {
  return AppSettingsRepository(database.requireOpenDatabase());
}

Future<void> pumpDashboardFrames(
  WidgetTester tester, {
  String targetText = 'DO THIS NOW',
}) async {
  for (var index = 0; index < 30; index++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    if (find.text(targetText).evaluate().isNotEmpty ||
        find.text('Something needs attention').evaluate().isNotEmpty) {
      return;
    }
  }
}

Future<void> pumpExecutionShell(
  WidgetTester tester,
  D365Database database,
  AppSetupRepository setupRepository, {
  double textScale = 1.0,
}) async {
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
        recoveryClockProvider.overrideWithValue(
          () => DateTime.utc(2026, 7, 6, 9, 30),
        ),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const ApplicationShellPage(),
        ),
      ),
    ),
  );
  await pumpDashboardFrames(tester);
}
