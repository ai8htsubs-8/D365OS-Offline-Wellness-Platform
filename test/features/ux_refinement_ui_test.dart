import 'package:d365_ritual_os/core/theme/app_theme.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/more_page.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/widgets/dashboard_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('loading state exposes a stable semantic skeleton', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: LoadingWidget()),
      ),
    );

    expect(find.bySemanticsLabel('Loading content'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('More grid remains usable on a narrow large-text display', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    final router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (context, state) => const MorePage()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.dark,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Tools and settings'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('About'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('About'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
