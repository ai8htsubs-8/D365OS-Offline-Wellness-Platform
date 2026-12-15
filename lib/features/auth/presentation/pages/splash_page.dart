import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/security/splash_navigation_service.dart';
import '../../../../core/theme/app_theme.dart';

final class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({this.decideTarget, this.navigateToTarget, super.key});

  final Future<SplashNavigationTarget> Function()? decideTarget;
  final void Function(SplashNavigationTarget target)? navigateToTarget;

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

final class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveNavigation());
  }

  Future<void> _resolveNavigation() async {
    final target =
        await (widget.decideTarget ??
            () => ref.read(splashNavigationServiceProvider).decide())();
    if (!mounted) {
      return;
    }
    final navigateToTarget = widget.navigateToTarget;
    if (navigateToTarget != null) {
      navigateToTarget(target);
      return;
    }
    context.go(_pathFor(target));
  }

  String _pathFor(SplashNavigationTarget target) {
    return switch (target) {
      SplashNavigationTarget.onboarding => AppRoute.onboarding.path,
      SplashNavigationTarget.pinSetup => AppRoute.pinSetup.path,
      SplashNavigationTarget.pinVerification => AppRoute.pinVerification.path,
      SplashNavigationTarget.shell => AppRoute.shell.path,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Icon(
                      Icons.calendar_month_outlined,
                      color: colors.onPrimary,
                      size: AppIconSizes.lg,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'D365OS',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Discipline. Progress. Transformation.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
