import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/biometric_setup_page.dart';
import '../../features/auth/presentation/pages/journey_start_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/pin_setup_page.dart';
import '../../features/auth/presentation/pages/pin_verify_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/dashboard/presentation/pages/application_shell_page.dart';
import '../../features/dashboard/presentation/pages/appearance_page.dart';
import '../../features/dashboard/presentation/pages/nutrition_page.dart';
import '../../features/dashboard/presentation/pages/notification_settings_page.dart';
import '../../features/dashboard/presentation/pages/recovery_page.dart';
import '../../features/dashboard/presentation/pages/reports_page.dart';
import '../../features/dashboard/presentation/pages/review_page.dart';
import '../../features/dashboard/presentation/pages/secondary_pages.dart';
import '../../features/dashboard/presentation/pages/settings_page.dart';
import '../../features/dashboard/presentation/pages/profile_page.dart';
import '../../features/dashboard/presentation/pages/workout_page.dart';
import 'app_route.dart';
import 'platform_route_page.dart';

GoRouter createAppRouter() {
  const implementedRoutes = <AppRoute>{
    AppRoute.splash,
    AppRoute.onboarding,
    AppRoute.pinSetup,
    AppRoute.pinVerification,
    AppRoute.biometricSetup,
    AppRoute.journeyStart,
    AppRoute.shell,
    AppRoute.workout,
    AppRoute.nutrition,
    AppRoute.appearance,
    AppRoute.recovery,
    AppRoute.review,
    AppRoute.reports,
    AppRoute.settings,
    AppRoute.profile,
    AppRoute.profileSetup,
    AppRoute.notifications,
    AppRoute.healthConnectStatus,
    AppRoute.futureFeatures,
    AppRoute.about,
  };

  return GoRouter(
    initialLocation: AppRoute.splash.path,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoute.splash.path,
        name: AppRoute.splash.routeName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoute.onboarding.path,
        name: AppRoute.onboarding.routeName,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoute.pinSetup.path,
        name: AppRoute.pinSetup.routeName,
        builder: (context, state) => const PinSetupPage(),
      ),
      GoRoute(
        path: AppRoute.pinVerification.path,
        name: AppRoute.pinVerification.routeName,
        builder: (context, state) => const PinVerifyPage(),
      ),
      GoRoute(
        path: AppRoute.biometricSetup.path,
        name: AppRoute.biometricSetup.routeName,
        builder: (context, state) => const BiometricSetupPage(),
      ),
      GoRoute(
        path: AppRoute.journeyStart.path,
        name: AppRoute.journeyStart.routeName,
        builder: (context, state) => const JourneyStartPage(),
      ),
      GoRoute(
        path: AppRoute.shell.path,
        name: AppRoute.shell.routeName,
        builder: (context, state) => const ApplicationShellPage(),
      ),
      GoRoute(
        path: AppRoute.workout.path,
        name: AppRoute.workout.routeName,
        builder: (context, state) =>
            const DashboardFeaturePage(title: 'Workout', child: WorkoutPage()),
      ),
      GoRoute(
        path: AppRoute.nutrition.path,
        name: AppRoute.nutrition.routeName,
        builder: (context, state) => const DashboardFeaturePage(
          title: 'Nutrition',
          child: NutritionPage(),
        ),
      ),
      GoRoute(
        path: AppRoute.appearance.path,
        name: AppRoute.appearance.routeName,
        builder: (context, state) => const DashboardFeaturePage(
          title: 'Appearance',
          child: AppearancePage(),
        ),
      ),
      GoRoute(
        path: AppRoute.recovery.path,
        name: AppRoute.recovery.routeName,
        builder: (context, state) => const DashboardFeaturePage(
          title: 'Recovery',
          child: RecoveryPage(),
        ),
      ),
      GoRoute(
        path: AppRoute.review.path,
        name: AppRoute.review.routeName,
        builder: (context, state) =>
            const DashboardFeaturePage(title: 'Review', child: ReviewPage()),
      ),
      GoRoute(
        path: AppRoute.reports.path,
        name: AppRoute.reports.routeName,
        builder: (context, state) => const ReportsPage(),
      ),
      GoRoute(
        path: AppRoute.settings.path,
        name: AppRoute.settings.routeName,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoute.profile.path,
        name: AppRoute.profile.routeName,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoute.profileSetup.path,
        name: AppRoute.profileSetup.routeName,
        builder: (context, state) => const ProfileSetupPage(),
      ),
      GoRoute(
        path: AppRoute.notifications.path,
        name: AppRoute.notifications.routeName,
        builder: (context, state) => const NotificationSettingsPage(),
      ),
      GoRoute(
        path: AppRoute.healthConnectStatus.path,
        name: AppRoute.healthConnectStatus.routeName,
        builder: (context, state) => const HealthConnectStatusPage(),
      ),
      GoRoute(
        path: AppRoute.futureFeatures.path,
        name: AppRoute.futureFeatures.routeName,
        builder: (context, state) => const FuturePage(),
      ),
      GoRoute(
        path: AppRoute.about.path,
        name: AppRoute.about.routeName,
        builder: (context, state) => const AboutPage(),
      ),
      for (final route in AppRoute.values)
        if (!implementedRoutes.contains(route))
          GoRoute(
            path: route.path,
            name: route.routeName,
            builder: (context, state) => PlatformRoutePage(title: route.label),
          ),
    ],
    errorBuilder: (context, state) =>
        const PlatformRoutePage(title: 'Unknown Route'),
  );
}
