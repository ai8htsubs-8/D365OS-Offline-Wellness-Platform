import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/achievement_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/daily_plan_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/security_profile_repository.dart';
import 'package:d365_ritual_os/core/security/app_setup_repository.dart';
import 'package:d365_ritual_os/core/security/auto_lock_service.dart';
import 'package:d365_ritual_os/core/security/biometric_auth_service.dart';
import 'package:d365_ritual_os/core/security/pin_auth_service.dart';
import 'package:d365_ritual_os/core/security/pin_hasher.dart';
import 'package:d365_ritual_os/core/security/splash_navigation_service.dart';
import 'package:d365_ritual_os/features/auth/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late AppSettingsRepository settingsRepository;
  late AppSetupRepository setupRepository;
  late SecurityProfileRepository securityRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    final db = database.requireOpenDatabase();
    settingsRepository = AppSettingsRepository(db);
    setupRepository = AppSetupRepository(
      settingsRepository: settingsRepository,
    );
    securityRepository = SecurityProfileRepository(db);
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'PIN setup stores only salted hash and verifies candidate PINs',
    () async {
      final service = PinAuthService(
        repository: securityRepository,
        hasher: PinHasher.deterministicForTests(seed: 42),
      );

      final created = await service.createPin('123456');
      final profile = await securityRepository.getActiveProfile();

      expect(created.isSuccess, isTrue);
      expect(profile, isNotNull);
      expect(profile!.pinHash, isNot('123456'));
      expect(profile.pinSalt, isNotEmpty);
      expect(await service.verifyPin('123456'), isTrue);
      expect(await service.verifyPin('654321'), isFalse);
    },
  );

  test('PIN setup rejects non-six-digit values', () async {
    final service = PinAuthService(
      repository: securityRepository,
      hasher: PinHasher(),
    );

    final result = await service.createPin('12345');

    expect(result.isFailure, isTrue);
    expect(await securityRepository.getActiveProfile(), isNull);
  });

  test('initial seeder runs once and persists selected start date', () async {
    final result1 = await setupRepository.completeInitialSetup(
      startDate: DateTime.utc(2026, 1, 1),
    );
    final result2 = await setupRepository.completeInitialSetup(
      startDate: DateTime.utc(2026, 1, 1),
    );

    final db = database.requireOpenDatabase();
    final plans = await DailyPlanRepository(db).list();
    final achievements = await AchievementRepository(db).list();

    expect(result1.seeded, isTrue);
    expect(result2.seeded, isFalse);
    expect(plans, hasLength(365));
    expect(achievements, hasLength(7));
    expect(await setupRepository.getJourneyStartDate(), '2026-01-01');
    expect(await setupRepository.isOnboardingComplete(), isTrue);
    expect(await setupRepository.isFirstLaunchComplete(), isTrue);
  });

  test('auto-lock service locks authenticated sessions after timeout', () {
    final service = AutoLockService(timeout: const Duration(minutes: 5));
    final backgroundedAt = DateTime.utc(2026, 1, 1, 10);

    expect(
      service.shouldLock(
        authenticated: true,
        backgroundedAt: backgroundedAt,
        resumedAt: backgroundedAt.add(const Duration(minutes: 4, seconds: 59)),
      ),
      isFalse,
    );
    expect(
      service.shouldLock(
        authenticated: true,
        backgroundedAt: backgroundedAt,
        resumedAt: backgroundedAt.add(const Duration(minutes: 5)),
      ),
      isTrue,
    );
  });

  test('biometric fallback continues when device is unsupported', () async {
    final service = BiometricAuthService(client: _UnsupportedBiometricClient());

    final result = await service.tryAuthenticate(reason: 'Unlock D365OS');

    expect(result.supported, isFalse);
    expect(result.authenticated, isFalse);
    expect(result.canContinueWithPin, isTrue);
  });

  test(
    'splash navigation chooses onboarding, pin setup, pin verification, then shell',
    () async {
      final service = SplashNavigationService(
        setupRepository: setupRepository,
        securityProfileRepository: securityRepository,
      );
      final pinService = PinAuthService(
        repository: securityRepository,
        hasher: PinHasher(),
      );

      expect(await service.decide(), SplashNavigationTarget.onboarding);

      await setupRepository.markOnboardingComplete();
      expect(await service.decide(), SplashNavigationTarget.pinSetup);

      await pinService.createPin('123456');
      expect(await service.decide(), SplashNavigationTarget.pinVerification);

      await setupRepository.markSessionAuthenticated();
      expect(await service.decide(), SplashNavigationTarget.shell);
    },
  );

  testWidgets('splash screen presents brand and tagline', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SplashPage(
          decideTarget: () async => SplashNavigationTarget.onboarding,
          navigateToTarget: (_) {},
        ),
      ),
    );

    expect(find.text('D365OS'), findsOneWidget);
    expect(find.text('Discipline. Progress. Transformation.'), findsOneWidget);
  });
}

final class _UnsupportedBiometricClient implements BiometricAuthClient {
  @override
  Future<bool> authenticate({required String reason}) async => false;

  @override
  Future<bool> canAuthenticate() async => false;
}
