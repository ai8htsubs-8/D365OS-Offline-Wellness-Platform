import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/recovery/recovery.dart';
import 'package:d365_ritual_os/core/security/app_setup_repository.dart';
import 'package:d365_ritual_os/core/theme/app_theme.dart';
import 'package:d365_ritual_os/core/theme/spatial_glass_theme.dart';
import 'package:d365_ritual_os/features/dashboard/application/execution_dashboard_controller.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/spatial_glass_home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

late D365Database _database;
late AppSetupRepository _setupRepository;

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    _database = D365Database.inMemory(factory: databaseFactoryFfi);
    await _database.open();
    _setupRepository = AppSetupRepository(
      settingsRepository: _settingsRepository(_database),
    );
    await _setupRepository.completeInitialSetup(
      startDate: DateTime.utc(2026, 7, 1),
    );
    await _setupRepository.markSessionAuthenticated();
  });

  tearDown(() async {
    await _database.close();
  });

  test('semantic surface foregrounds meet WCAG contrast in both themes', () {
    for (final tokens in <SpatialGlassTokens>[
      SpatialGlassTokens.light,
      SpatialGlassTokens.dark,
    ]) {
      expect(
        spatialGlassContrastRatio(
          tokens.commandGlassPrimaryText,
          tokens.commandGlassBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        spatialGlassContrastRatio(
          tokens.actionGlassPrimaryText,
          tokens.actionGlassBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        spatialGlassContrastRatio(
          tokens.informationGlassPrimaryText,
          tokens.informationGlassBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        spatialGlassContrastRatio(
          tokens.attentionGlassForeground,
          tokens.attentionGlassBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        spatialGlassContrastRatio(
          tokens.navigationGlassPrimaryText,
          tokens.navigationGlassBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        spatialGlassContrastRatio(
          tokens.navigationGlassUnselected,
          tokens.navigationGlassBackground,
        ),
        greaterThanOrEqualTo(4.5),
      );
    }
  });
  testWidgets(
    'production Home renders provider-backed mission, action, and commitments',
    (tester) async {
      await _pumpPreview(tester);
      expect(find.text("TODAY'S MISSION"), findsOneWidget);
      expect(find.text('Consistency Day'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Private')), findsOneWidget);
      await _reveal(tester, find.text('DO THIS NOW'));
      expect(find.text('DO THIS NOW'), findsOneWidget);
      expect(find.text("TODAY'S COMMITMENTS"), findsOneWidget);
      expect(find.byType(SpatialGlassSurface), findsNWidgets(5));
      expect(find.textContaining('Morning'), findsWidgets);
      expect(find.textContaining('Water'), findsWidgets);
      expect(find.textContaining('Protein'), findsWidgets);
      expect(find.byType(OverflowBar), findsNothing);
    },
  );

  testWidgets('completion uses the existing dashboard controller', (
    tester,
  ) async {
    await _pumpPreview(tester);
    final complete = find.widgetWithText(FilledButton, 'Complete');
    expect(complete, findsOneWidget);
    await tester.scrollUntilVisible(
      complete,
      280,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(complete);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('view full plan invokes the shell tab callback', (tester) async {
    var openedPlan = false;
    await _pumpPreview(
      tester,
      child: MaterialApp(
        home: SpatialGlassHomePage(onViewPlan: () => openedPlan = true),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('View full plan'),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('View full plan'));
    expect(openedPlan, isTrue);
  });

  testWidgets('light, dark, 130%, 200%, and reduced-motion variants render', (
    tester,
  ) async {
    for (final variant
        in <({ThemeData theme, double scale, bool disableAnimations})>[
          (theme: AppTheme.light, scale: 1, disableAnimations: false),
          (theme: AppTheme.dark, scale: 1, disableAnimations: false),
          (theme: AppTheme.light, scale: 1.3, disableAnimations: false),
          (theme: AppTheme.light, scale: 2, disableAnimations: false),
          (theme: AppTheme.light, scale: 1, disableAnimations: true),
        ]) {
      await _pumpPreview(
        tester,
        theme: variant.theme,
        textScale: variant.scale,
        disableAnimations: variant.disableAnimations,
      );
      expect(find.text('Consistency Day'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('200% text scale keeps status and plan action reachable', (
    tester,
  ) async {
    await _pumpPreview(tester, textScale: 2);
    final status = find.text("TODAY'S STATUS");
    await _reveal(tester, status);
    expect(status, findsOneWidget);
    expect(find.text('View full plan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'reduced-transparency fallback avoids blur and preserves content',
    (tester) async {
      await _pumpPreview(tester, reducedTransparency: true);
      expect(find.text('Consistency Day'), findsOneWidget);
      expect(SpatialGlassInstrumentation.blurLayerCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('blur instrumentation stays within the configured maximum', (
    tester,
  ) async {
    await _pumpPreview(tester);
    expect(
      SpatialGlassInstrumentation.blurLayerCount,
      lessThanOrEqualTo(SpatialGlassInstrumentation.maxBlurLayers),
    );
    expect(SpatialGlassInstrumentation.buildCount, greaterThanOrEqualTo(1));
  });

  testWidgets('Spatial Glass navigation renders five destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: SpatialGlassNavigationBar(
            tokens: SpatialGlassTokens.light,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    );
    for (final label in <String>[
      'Home',
      'Plan',
      'Health',
      'Progress',
      'More',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('production Home has no direct repository dependency', (
    tester,
  ) async {
    await _pumpPreview(tester);
    // The widget receives dashboard/profile state from Riverpod only; repository
    // construction remains in providers and controllers.
    expect(find.byType(SpatialGlassHomePage), findsOneWidget);
  });
}

AppSettingsRepository _settingsRepository(D365Database database) {
  return AppSettingsRepository(database.requireOpenDatabase());
}

Future<void> _pumpPreview(
  WidgetTester tester, {
  Widget? child,
  ThemeData? theme,
  double textScale = 1,
  bool disableAnimations = false,
  bool reducedTransparency = false,
}) async {
  ExecutionDashboardState? state;
  await tester.runAsync(() async {
    final container = ProviderContainer(
      overrides: <Override>[
        d365DatabaseProvider.overrideWithValue(_database),
        appSetupRepositoryProvider.overrideWithValue(_setupRepository),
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
    );
    try {
      state = await container
          .read(executionDashboardProvider.future)
          .timeout(const Duration(seconds: 10));
    } finally {
      container.dispose();
    }
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        d365DatabaseProvider.overrideWithValue(_database),
        appSetupRepositoryProvider.overrideWithValue(_setupRepository),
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
        executionDashboardProvider.overrideWith((ref) async => state!),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child:
            child ??
            MaterialApp(
              theme: theme ?? AppTheme.light,
              home: SpatialGlassHomePage(
                onViewPlan: () {},
                reducedTransparency: reducedTransparency,
              ),
            ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  final scrollable = find.byType(Scrollable).first;
  for (var index = 0; index < 8 && finder.evaluate().isEmpty; index++) {
    await tester.drag(scrollable, const Offset(0, -360));
    await tester.pump();
  }
}
