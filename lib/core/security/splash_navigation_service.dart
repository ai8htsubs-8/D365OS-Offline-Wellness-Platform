import '../database/repositories/security_profile_repository.dart';
import 'app_setup_repository.dart';

enum SplashNavigationTarget { onboarding, pinSetup, pinVerification, shell }

final class SplashNavigationService {
  const SplashNavigationService({
    required this.setupRepository,
    required this.securityProfileRepository,
  });

  final AppSetupRepository setupRepository;
  final SecurityProfileRepository securityProfileRepository;

  Future<SplashNavigationTarget> decide() async {
    if (setupRepository.isSessionAuthenticated) {
      return SplashNavigationTarget.shell;
    }
    final onboardingComplete = await setupRepository.isOnboardingComplete();
    if (!onboardingComplete) {
      return SplashNavigationTarget.onboarding;
    }
    final profile = await securityProfileRepository.getActiveProfile();
    if (profile == null || !profile.hasPin) {
      return SplashNavigationTarget.pinSetup;
    }
    return SplashNavigationTarget.pinVerification;
  }
}
