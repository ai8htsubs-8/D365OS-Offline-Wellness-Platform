import '../database/models/model_helpers.dart';
import '../database/repositories/achievement_repository.dart';
import '../database/repositories/app_settings_repository.dart';
import '../database/repositories/daily_plan_repository.dart';
import '../database/seed/database_seeder.dart';

final class InitialSetupResult {
  const InitialSetupResult({required this.seeded});

  final bool seeded;
}

final class AppSetupRepository {
  AppSetupRepository({required this.settingsRepository});

  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String firstLaunchCompleteKey = 'first_launch_complete';
  static const String journeyStartDateKey = 'journey_start_date';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String sessionTimeoutSecondsKey = 'session_timeout_seconds';
  static const String initialSeedCompleteKey = 'initial_seed_complete';

  final AppSettingsRepository settingsRepository;
  bool _sessionAuthenticated = false;

  Future<bool> isOnboardingComplete() => _getBool(onboardingCompleteKey);

  Future<bool> isFirstLaunchComplete() => _getBool(firstLaunchCompleteKey);

  Future<bool> isBiometricEnabled() => _getBool(biometricEnabledKey);

  Future<String?> getJourneyStartDate() =>
      settingsRepository.getValue(journeyStartDateKey);

  Future<int> getSessionTimeoutSeconds() async {
    final value = await settingsRepository.getValue(sessionTimeoutSecondsKey);
    return int.tryParse(value ?? '') ?? 300;
  }

  Future<void> markOnboardingComplete() async {
    await _setBool(onboardingCompleteKey, true);
  }

  Future<void> markFirstLaunchComplete() async {
    await _setBool(firstLaunchCompleteKey, true);
  }

  Future<void> markSessionAuthenticated() async {
    _sessionAuthenticated = true;
  }

  void clearSessionAuthentication() {
    _sessionAuthenticated = false;
  }

  bool get isSessionAuthenticated => _sessionAuthenticated;

  Future<void> saveBiometricEnabled(bool value) =>
      _setBool(biometricEnabledKey, value);

  Future<void> saveSessionTimeoutSeconds(int value) {
    return settingsRepository.setValue(
      sessionTimeoutSecondsKey,
      value.toString(),
      valueType: 'int',
    );
  }

  Future<void> saveJourneyStartDate(String localDateValue) {
    return settingsRepository.setValue(
      journeyStartDateKey,
      localDateValue,
      valueType: 'date',
    );
  }

  Future<InitialSetupResult> completeInitialSetup({
    required DateTime startDate,
  }) async {
    final normalizedStartDate = DateTime.utc(
      startDate.year,
      startDate.month,
      startDate.day,
    );
    final db = settingsRepository.db;
    final seededAlready = await _getBool(initialSeedCompleteKey);
    await markOnboardingComplete();
    await markFirstLaunchComplete();
    await saveSessionTimeoutSeconds(300);
    await saveJourneyStartDate(localDate(normalizedStartDate));

    if (seededAlready) {
      return const InitialSetupResult(seeded: false);
    }

    final seeder = DatabaseSeeder(db);
    await seeder.seedDefaultSettings();
    await seeder.seedDefaultAchievements();
    await seeder.seedDailyPlans(startDate: normalizedStartDate);

    final plans = await DailyPlanRepository(db).list();
    final achievements = await AchievementRepository(db).list();
    if (plans.length == 365 && achievements.length >= 7) {
      await _setBool(initialSeedCompleteKey, true);
      return const InitialSetupResult(seeded: true);
    }
    return const InitialSetupResult(seeded: false);
  }

  Future<bool> _getBool(String key) async {
    return (await settingsRepository.getValue(key)) == 'true';
  }

  Future<void> _setBool(String key, bool value) {
    return settingsRepository.setValue(
      key,
      value.toString(),
      valueType: 'bool',
    );
  }
}
