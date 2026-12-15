import '../../database/repositories/app_settings_repository.dart';
import '../models/profile_models.dart';
import '../repositories/user_profile_repository.dart';

final class ProfileMigrationService {
  const ProfileMigrationService({
    required this.repository,
    required this.settings,
  });
  final UserProfileRepository repository;
  final AppSettingsRepository settings;

  Future<UserProfile> ensureProfile() async {
    final existing = await repository.getActive();
    final startDate = await settings.getValue('journey_start_date');
    if (existing != null) {
      if (existing.journeyStartDate == null && startDate != null) {
        return repository.save(existing.copyWith(journeyStartDate: startDate));
      }
      return existing;
    }
    final smoking =
        await settings.getValue('smoking_tracking_enabled') == 'true';
    final notificationsEnabled =
        await settings.getValue('notifications_enabled') == 'true';
    final privateLockScreenText =
        await settings.getValue('notification_private_lock_screen') != 'false';
    final quietStart = _hour(
      await settings.getValue('notification_quiet_start_hour'),
      22,
    );
    final quietEnd = _hour(
      await settings.getValue('notification_quiet_end_hour'),
      6,
    );
    final healthConnect =
        await settings.getValue('health_connect_enabled') == 'true';
    final isMigratedInstallation =
        await settings.getValue('onboarding_complete') == 'true';
    final health = <HealthModule>{
      HealthModule.steps,
      HealthModule.hydration,
      HealthModule.sleep,
      HealthModule.nutrition,
      HealthModule.workouts,
      HealthModule.recovery,
    };
    if (smoking) health.add(HealthModule.smoking);
    if (healthConnect) health.add(HealthModule.healthConnect);
    final now = DateTime.now().toUtc();
    final profile = UserProfile(
      preferredName: 'D',
      preferredAddress: 'D',
      primaryGoal: PrimaryGoal.discipline,
      unitSystem: UnitSystem.metric,
      journeyStartDate: startDate,
      smokingEnabled: smoking,
      smokingBaseline: await _intSetting('smoking_baseline'),
      smokingGoal: await _intSetting('smoking_goal'),
      healthModules: health,
      customExclusions: isMigratedInstallation
          ? const <String>['curd', 'yogurt', 'yoghurt']
          : const <String>[],
      appearanceModules: await _appearanceModules(),
      notificationCategories: _notificationCategories(
        await settings.getValue('notification_enabled_kinds'),
      ),
      notificationsEnabled: notificationsEnabled,
      privateLockScreenText: privateLockScreenText,
      quietStart: '$quietStart:00'.padLeft(5, '0'),
      quietEnd: '$quietEnd:00'.padLeft(5, '0'),
      profileComplete: false,
      profileCreatedAt: now,
      profileUpdatedAt: now,
    );
    final saved = await repository.create(profile);
    await settings.setValue(
      'profile_migration_complete',
      'true',
      valueType: 'bool',
    );
    await settings.setValue(
      'profile_completion_prompt_dismissed',
      'false',
      valueType: 'bool',
    );
    return saved;
  }

  Future<bool> needsCompletionPrompt() async {
    final profile = await repository.getActive();
    if (profile == null || profile.profileComplete) return false;
    return await settings.getValue('profile_completion_prompt_dismissed') !=
        'true';
  }

  Future<void> dismissCompletionPrompt() => settings.setValue(
    'profile_completion_prompt_dismissed',
    'true',
    valueType: 'bool',
  );

  Future<int?> _intSetting(String key) async =>
      int.tryParse(await settings.getValue(key) ?? '');

  Future<Set<AppearanceModule>> _appearanceModules() async {
    final modules = <AppearanceModule>{};
    if (await settings.getValue('buzz_cut_interval_days') != null) {
      modules
        ..add(AppearanceModule.buzzCut)
        ..add(AppearanceModule.scalp);
    }
    if (await settings.getValue('beard_trim_interval_days') != null) {
      modules.add(AppearanceModule.beard);
    }
    if (await settings.getValue('progress_photo_interval_days') != null) {
      modules.add(AppearanceModule.progressPhotos);
    }
    if (await settings.getValue('measurement_interval_days') != null) {
      modules.add(AppearanceModule.bodyMeasurements);
    }
    return modules;
  }

  int _hour(String? value, int fallback) {
    final parsed = int.tryParse(value ?? '');
    return parsed != null && parsed >= 0 && parsed <= 23 ? parsed : fallback;
  }

  Set<NotificationCategory> _notificationCategories(String? value) {
    if (value == null || value.trim().isEmpty || value == 'none') {
      return Set<NotificationCategory>.of(NotificationCategory.values);
    }
    final names = value.split(',').map((item) => item.trim()).toSet();
    return NotificationCategory.values
        .where((item) => names.contains(item.name))
        .toSet();
  }
}
