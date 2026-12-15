import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/profile/migration/profile_migration_service.dart';
import 'package:d365_ritual_os/core/profile/models/profile_models.dart';
import 'package:d365_ritual_os/core/profile/personalization/personalization_engine_service.dart';
import 'package:d365_ritual_os/core/profile/repositories/user_profile_repository.dart';
import 'package:d365_ritual_os/core/profile/services/profile_backup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late UserProfileRepository profiles;
  late AppSettingsRepository settings;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    final db = database.requireOpenDatabase();
    profiles = UserProfileRepository(db);
    settings = AppSettingsRepository(db);
  });

  tearDown(() => database.close());

  test('profile round trip preserves immutable preferences', () {
    final profile = UserProfile(
      preferredName: 'Asha',
      primaryGoal: PrimaryGoal.strength,
      journeyStartDate: '2026-07-19',
      healthModules: const {HealthModule.workouts},
      customExclusions: const ['curd'],
    );
    expect(UserProfile.fromJson(profile.toJson()), profile);
    expect(UserProfile.fromMap(profile.toMap()), profile);
    expect(profile.validate().isValid, isTrue);
  });

  test('migration is idempotent and preserves legacy settings', () async {
    await settings.setValue('onboarding_complete', 'true');
    await settings.setValue('smoking_tracking_enabled', 'true');
    await settings.setValue('health_connect_enabled', 'true');
    await settings.setValue('notifications_enabled', 'true');
    await settings.setValue('notification_enabled_kinds', 'hydration,workout');
    final migration = ProfileMigrationService(
      repository: profiles,
      settings: settings,
    );
    final first = await migration.ensureProfile();
    final second = await migration.ensureProfile();
    expect(first.id, second.id);
    expect(second.healthModules, contains(HealthModule.healthConnect));
    expect(second.smokingEnabled, isTrue);
    expect(second.notificationsEnabled, isTrue);
    expect(
      second.notificationCategories,
      contains(NotificationCategory.hydration),
    );
    expect(second.customExclusions, contains('curd'));
    expect(await profiles.list(), hasLength(1));
  });

  test('personalization decisions are deterministic', () {
    final profile = UserProfile(
      preferredName: 'Asha',
      primaryGoal: PrimaryGoal.generalHealth,
      healthModules: const {HealthModule.steps},
      equipment: const {ExerciseEquipment.none},
      customExclusions: const ['curd'],
    );
    final engine = const PersonalizationEngineService();
    final context = engine.context(profile);
    expect(engine.allowsSmoking(profile).allowed, isFalse);
    expect(engine.allowsWorkout(profile).allowed, isFalse);
    expect(context.excludesFood('curd'), isTrue);
    expect(context.allowsEquipment(ExerciseEquipment.dumbbells), isFalse);
  });

  test('profile backup exports and restores locally', () async {
    final saved = await profiles.create(
      UserProfile.create(
        preferredName: 'Asha',
        primaryGoal: PrimaryGoal.generalHealth,
      ),
    );
    final backup = ProfileBackupService(profiles);
    final payload = await backup.exportProfile();
    expect(payload['schemaVersion'], 1);
    final restored = await backup.restoreProfile(payload);
    expect(restored?.preferredName, saved.preferredName);
  });
}
