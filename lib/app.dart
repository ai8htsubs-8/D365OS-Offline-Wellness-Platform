import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/dependency_providers.dart';
import 'core/constants/app_constants.dart';
import 'core/health_engine/health_engine.dart';
import 'core/router/app_route.dart';
import 'core/theme/app_theme.dart';

final class D365OSApp extends ConsumerWidget {
  const D365OSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeManagerProvider);
    return SessionLockScope(
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        routerConfig: router,
      ),
    );
  }
}

final class SessionLockScope extends ConsumerStatefulWidget {
  const SessionLockScope({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SessionLockScope> createState() => _SessionLockScopeState();
}

final class _SessionLockScopeState extends ConsumerState<SessionLockScope>
    with WidgetsBindingObserver {
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _backgroundedAt ??= DateTime.now().toUtc();
        break;
      case AppLifecycleState.resumed:
        _handleResume();
    }
  }

  void _handleResume() {
    final setupRepository = ref.read(appSetupRepositoryProvider);
    final shouldLock = ref
        .read(autoLockServiceProvider)
        .shouldLock(
          authenticated: setupRepository.isSessionAuthenticated,
          backgroundedAt: _backgroundedAt,
          resumedAt: DateTime.now().toUtc(),
        );
    _backgroundedAt = null;
    if (!shouldLock) {
      unawaited(ref.read(notificationEngineProvider).reconcile());
      unawaited(
        ref.read(healthConnectSyncServiceProvider).reconcile().then((_) {
          ref.invalidate(healthConnectStatusProvider);
          ref.invalidate(healthSummaryProvider);
        }),
      );
      return;
    }
    setupRepository.clearSessionAuthentication();
    ref.read(appRouterProvider).go(AppRoute.pinVerification.path);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

final class BootstrapFailureApp extends StatelessWidget {
  const BootstrapFailureApp({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      home: Scaffold(body: Center(child: Text(message))),
    );
  }
}
