import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sqflite/sqflite.dart';

import '../backup/backup_services.dart';
import '../database/d365_database.dart';
import '../database/database_manager.dart';
import '../database/database_service.dart';
import '../database/migration_manager.dart';
import '../database/repositories/app_settings_repository.dart';
import '../database/repositories/audit_log_repository.dart';
import '../database/repositories/security_profile_repository.dart';
import '../health/health_provider.dart';
import '../health_connect/health_connect_client.dart';
import '../health_connect/health_connect_models.dart';
import '../health_connect/health_connect_repository.dart';
import '../health_connect/health_connect_sync_service.dart';
import '../logging/app_logger.dart';
import '../knowledge/repositories/knowledge_repository.dart';
import '../knowledge/services/knowledge_service.dart';
import '../notifications/notification_service.dart';
import '../notifications/notification_data_source.dart';
import '../notifications/notification_engine_service.dart';
import '../notifications/notification_permission_manager.dart';
import '../notifications/notification_preferences_repository.dart';
import '../database/repositories/ritual_task_repository.dart';
import '../planning/planning.dart';
import '../notifications/reminder_repository.dart';
import '../notifications/reminder_scheduler.dart';
import '../profile/migration/profile_migration_service.dart';
import '../profile/models/profile_models.dart';
import '../profile/personalization/personalization_engine_service.dart';
import '../profile/repositories/user_profile_repository.dart';
import '../profile/services/profile_setup_coordinator.dart';
import '../router/app_router.dart';
import '../rules/daily_plan_generator.dart';
import '../rules/rule_engine.dart';
import '../security/app_setup_repository.dart';
import '../security/auto_lock_manager.dart';
import '../security/auto_lock_service.dart';
import '../security/biometric_auth_service.dart';
import '../security/biometric_manager.dart';
import '../security/pin_auth_service.dart';
import '../security/pin_hasher.dart';
import '../security/pin_manager.dart';
import '../security/secure_storage_service.dart';
import '../security/security_manager.dart';
import '../security/session_manager.dart';
import '../security/splash_navigation_service.dart';
import '../settings/app_settings.dart';
import '../settings/settings_repository.dart' as user_settings;
import '../theme/theme_manager.dart';
import 'app_environment.dart';

final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.production(),
);

final themeManagerProvider = StateNotifierProvider<ThemeManager, ThemeMode>(
  (ref) => ThemeManager(),
);

final appRouterProvider = Provider<GoRouter>((ref) => createAppRouter());

final logStoreProvider = Provider<LogStore>((ref) => MemoryLogStore());

final appLoggerProvider = Provider<AppLogger>(
  (ref) => AppLogger(store: ref.watch(logStoreProvider)),
);

final crashLoggerProvider = Provider<CrashLogger>(
  (ref) => CrashLogger(logger: ref.watch(appLoggerProvider)),
);

final d365DatabaseProvider = Provider<D365Database>((ref) {
  throw StateError('D365 database has not been initialized');
});

final appDatabaseProvider = Provider<Database>(
  (ref) => ref.watch(d365DatabaseProvider).requireOpenDatabase(),
);

final auditLogRepositoryProvider = Provider<AuditLogRepository>(
  (ref) => AuditLogRepository(ref.watch(appDatabaseProvider)),
);

final appSettingsRepositoryProvider = Provider<AppSettingsRepository>(
  (ref) => AppSettingsRepository(ref.watch(appDatabaseProvider)),
);

final securityProfileRepositoryProvider = Provider<SecurityProfileRepository>(
  (ref) => SecurityProfileRepository(ref.watch(appDatabaseProvider)),
);

final appSetupRepositoryProvider = Provider<AppSetupRepository>(
  (ref) => AppSetupRepository(
    settingsRepository: ref.watch(appSettingsRepositoryProvider),
  ),
);

final secureStorageBackendProvider = Provider<SecureStorageBackend>(
  (ref) => FlutterSecureStorageBackend(),
);

final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) =>
      SecureStorageService(backend: ref.watch(secureStorageBackendProvider)),
);

final pinHasherProvider = Provider<PinHasher>((ref) => PinHasher());

final pinManagerProvider = Provider<PinManager>(
  (ref) => PinManager(
    storage: ref.watch(secureStorageServiceProvider),
    hasher: ref.watch(pinHasherProvider),
  ),
);

final pinAuthServiceProvider = Provider<PinAuthService>(
  (ref) => PinAuthService(
    repository: ref.watch(securityProfileRepositoryProvider),
    hasher: ref.watch(pinHasherProvider),
  ),
);

final biometricClientProvider = Provider<LocalAuthBiometricClient>(
  (ref) => LocalAuthBiometricClient(),
);

final biometricManagerProvider = Provider<BiometricManager>(
  (ref) => BiometricManager(client: ref.watch(biometricClientProvider)),
);

final biometricAuthServiceProvider = Provider<BiometricAuthService>(
  (ref) => BiometricAuthService(client: ref.watch(biometricClientProvider)),
);

final sessionManagerProvider = Provider<SessionManager>(
  (ref) => SessionManager(),
);

final autoLockManagerProvider = Provider<AutoLockManager>(
  (ref) => const AutoLockManager(timeout: Duration(minutes: 5)),
);

final autoLockServiceProvider = Provider<AutoLockService>(
  (ref) => const AutoLockService(timeout: Duration(minutes: 5)),
);

final splashNavigationServiceProvider = Provider<SplashNavigationService>(
  (ref) => SplashNavigationService(
    setupRepository: ref.watch(appSetupRepositoryProvider),
    securityProfileRepository: ref.watch(securityProfileRepositoryProvider),
  ),
);

final securityManagerProvider = Provider<SecurityManager>(
  (ref) => SecurityManager(
    pinManager: ref.watch(pinManagerProvider),
    biometricManager: ref.watch(biometricManagerProvider),
    sessionManager: ref.watch(sessionManagerProvider),
    autoLockManager: ref.watch(autoLockManagerProvider),
  ),
);

final ritualTaskRepositoryProvider = Provider<RitualTaskRepository>(
  (ref) => RitualTaskRepository(ref.watch(appDatabaseProvider)),
);

final missionInstanceRepositoryProvider = Provider<MissionInstanceRepository>(
  (ref) => MissionInstanceRepository(ref.watch(appDatabaseProvider)),
);

final routineInstanceRepositoryProvider = Provider<RoutineInstanceRepository>(
  (ref) => RoutineInstanceRepository(ref.watch(appDatabaseProvider)),
);

final executionPlanRepositoryProvider = Provider<ExecutionPlanRepository>(
  (ref) => ExecutionPlanRepository(ref.watch(appDatabaseProvider)),
);

final journeyStateServiceProvider = Provider<JourneyStateService>(
  (ref) => JourneyStateService(
    settingsRepository: ref.watch(appSettingsRepositoryProvider),
    knowledgeRepository: ref.watch(knowledgeRepositoryProvider),
  ),
);

final phaseEngineProvider = Provider<PhaseEngine>(
  (ref) =>
      PhaseEngine(knowledgeRepository: ref.watch(knowledgeRepositoryProvider)),
);

final missionGeneratorProvider = Provider<MissionGenerator>(
  (ref) => MissionGenerator(
    knowledgeRepository: ref.watch(knowledgeRepositoryProvider),
  ),
);

final routineGeneratorProvider = Provider<RoutineGenerator>(
  (ref) => RoutineGenerator(
    knowledgeRepository: ref.watch(knowledgeRepositoryProvider),
  ),
);

final planningTaskGeneratorProvider = Provider<TaskGenerator>(
  (ref) => TaskGenerator(
    knowledgeRepository: ref.watch(knowledgeRepositoryProvider),
    taskRepository: ref.watch(ritualTaskRepositoryProvider),
  ),
);

final planningRuleEngineProvider = Provider<PlanningRuleEngine>(
  (ref) => PlanningRuleEngine(
    knowledgeRepository: ref.watch(knowledgeRepositoryProvider),
  ),
);

final executionPlanServiceProvider = Provider<ExecutionPlanService>(
  (ref) => ExecutionPlanService(
    knowledgeRepository: ref.watch(knowledgeRepositoryProvider),
    missionRepository: ref.watch(missionInstanceRepositoryProvider),
    routineRepository: ref.watch(routineInstanceRepositoryProvider),
    executionPlanRepository: ref.watch(executionPlanRepositoryProvider),
  ),
);

final planningCoordinatorProvider = Provider<DailyPlanningCoordinator>(
  (ref) => DailyPlanningCoordinator(
    journeyStateService: ref.watch(journeyStateServiceProvider),
    phaseEngine: ref.watch(phaseEngineProvider),
    missionGenerator: ref.watch(missionGeneratorProvider),
    routineGenerator: ref.watch(routineGeneratorProvider),
    taskGenerator: ref.watch(planningTaskGeneratorProvider),
    ruleEngine: ref.watch(planningRuleEngineProvider),
    executionPlanService: ref.watch(executionPlanServiceProvider),
    profileRepository: ref.watch(userProfileRepositoryProvider),
  ),
);

final coordinatorProvider = Provider<DailyPlanningCoordinator>(
  (ref) => ref.watch(planningCoordinatorProvider),
);

final planningProvider = Provider<PlanningService>(
  (ref) => PlanningService(coordinator: ref.watch(planningCoordinatorProvider)),
);

final executionServiceProvider = Provider<ExecutionService>(
  (ref) =>
      ExecutionService(taskRepository: ref.watch(ritualTaskRepositoryProvider)),
);

final journeySummaryServiceProvider = Provider<JourneySummaryService>(
  (ref) => JourneySummaryService(
    journeyStateService: ref.watch(journeyStateServiceProvider),
  ),
);

final journeyProvider = FutureProvider<JourneyState>(
  (ref) => ref.watch(journeyStateServiceProvider).load(),
);

final missionProvider = FutureProvider<MissionInstance>((ref) async {
  final journey = await ref.watch(journeyProvider.future);
  return ref
      .watch(missionGeneratorProvider)
      .generate(
        journeyState: journey,
        previousCompletionRate: journey.daysCompleted == 0 ? 1 : 0.9,
        currentStreak: journey.daysCompleted,
      );
});

final routineProvider = FutureProvider<List<RoutineInstance>>((ref) async {
  final journey = await ref.watch(journeyProvider.future);
  final mission = await ref.watch(missionProvider.future);
  return ref
      .watch(routineGeneratorProvider)
      .generate(
        mission: mission,
        phase: journey.currentPhase,
        generatedDate: journey.today,
      );
});

final executionPlanProvider = FutureProvider<ExecutionPlan>(
  (ref) => ref.watch(planningCoordinatorProvider).ensurePlan(),
);
final knowledgeRepositoryProvider = Provider<KnowledgeRepository>(
  (ref) => DefaultKnowledgeRepository(),
);

final knowledgeServiceProvider = Provider<KnowledgeService>(
  (ref) => KnowledgeService(repository: ref.watch(knowledgeRepositoryProvider)),
);
final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => SqfliteDatabaseService(),
);

final databaseManagerProvider = Provider<DatabaseManager>(
  (ref) => DatabaseManager(service: ref.watch(databaseServiceProvider)),
);

final migrationManagerProvider = Provider<MigrationManager>(
  (ref) => MigrationManager.empty(),
);

final ruleEngineProvider = Provider<RuleEngine>(
  (ref) => RuleEngine(rules: const []),
);

final dailyPlanGeneratorProvider = Provider<DailyPlanGenerator>(
  (ref) => DailyPlanGenerator(ruleEngine: ref.watch(ruleEngineProvider)),
);

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => SqliteNotificationReminderRepository(ref.watch(appDatabaseProvider)),
);

final flutterLocalNotificationsPluginProvider =
    Provider<FlutterLocalNotificationsPlugin>(
      (ref) => FlutterLocalNotificationsPlugin(),
    );

final notificationPreferencesStoreProvider =
    Provider<NotificationPreferencesStore>(
      (ref) => DatabaseNotificationPreferencesStore(
        ref.watch(appSettingsRepositoryProvider),
      ),
    );

final notificationPermissionClientProvider =
    Provider<NotificationPermissionClient>(
      (ref) => FlutterNotificationPermissionClient(
        ref.watch(flutterLocalNotificationsPluginProvider),
      ),
    );

final notificationPermissionManagerProvider =
    Provider<NotificationPermissionManager>(
      (ref) => NotificationPermissionManager(
        client: ref.watch(notificationPermissionClientProvider),
      ),
    );

final notificationDataSourceProvider = Provider<NotificationDataSource>(
  (ref) => DatabaseNotificationDataSource(
    db: ref.watch(appDatabaseProvider),
    tasks: ref.watch(ritualTaskRepositoryProvider),
    settings: ref.watch(appSettingsRepositoryProvider),
    profileRepository: ref.watch(userProfileRepositoryProvider),
  ),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => FlutterLocalNotificationService(
    ref.watch(flutterLocalNotificationsPluginProvider),
  ),
);

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => ReminderScheduler(
    repository: ref.watch(reminderRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
  ),
);

final notificationEngineProvider = Provider<NotificationEngineService>(
  (ref) => NotificationEngineService(
    dataSource: ref.watch(notificationDataSourceProvider),
    repository: ref.watch(reminderRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
    permissionManager: ref.watch(notificationPermissionManagerProvider),
    preferencesStore: ref.watch(notificationPreferencesStoreProvider),
  ),
);

final notificationStatusProvider = FutureProvider<NotificationEngineStatus>((
  ref,
) async {
  final result = await ref.watch(notificationEngineProvider).status();
  return result.when(
    success: (status) => status,
    failure: (failure) => throw StateError(failure.message),
  );
});

final healthProvider = Provider<HealthProvider>(
  (ref) => ManualHealthProvider(),
);

final healthConnectClientProvider = Provider<HealthConnectClient>(
  (ref) => FlutterHealthConnectClient(),
);

final healthConnectRepositoryProvider = Provider<HealthConnectRepository>(
  (ref) => HealthConnectRepository(ref.watch(appDatabaseProvider)),
);

final healthConnectSyncServiceProvider = Provider<HealthConnectSyncService>(
  (ref) => HealthConnectSyncService(
    client: ref.watch(healthConnectClientProvider),
    repository: ref.watch(healthConnectRepositoryProvider),
    settings: ref.watch(appSettingsRepositoryProvider),
    profileRepository: ref.watch(userProfileRepositoryProvider),
  ),
);

final healthConnectStatusProvider = FutureProvider<HealthConnectStatus>((
  ref,
) async {
  final result = await ref.watch(healthConnectSyncServiceProvider).status();
  return result.when(
    success: (status) => status,
    failure: (failure) => throw StateError(failure.message),
  );
});

final settingsRepositoryProvider = Provider<user_settings.SettingsRepository>(
  (ref) => user_settings.InMemorySettingsRepository(),
);

final appSettingsProvider = FutureProvider<AppSettings>((ref) async {
  final result = await ref.watch(settingsRepositoryProvider).load();
  return result.when(
    success: (settings) => settings,
    failure: (_) => AppSettings.defaults(),
  );
});

final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) => UserProfileRepository(ref.watch(appDatabaseProvider)),
);
final profileMigrationServiceProvider = Provider<ProfileMigrationService>(
  (ref) => ProfileMigrationService(
    repository: ref.watch(userProfileRepositoryProvider),
    settings: ref.watch(appSettingsRepositoryProvider),
  ),
);
final profileSetupCoordinatorProvider = Provider<ProfileSetupCoordinator>(
  (ref) => ProfileSetupCoordinator(
    repository: ref.watch(userProfileRepositoryProvider),
    auditRepository: ref.watch(auditLogRepositoryProvider),
  ),
);
final personalizationEngineProvider = Provider<PersonalizationEngineService>(
  (ref) => const PersonalizationEngineService(),
);
final userProfileProvider = FutureProvider<UserProfile?>(
  (ref) => ref.watch(profileMigrationServiceProvider).ensureProfile(),
);
final personalizationContextProvider = FutureProvider<PersonalizationContext?>((
  ref,
) async {
  final profile = await ref.watch(userProfileProvider.future);
  return profile == null
      ? null
      : ref.watch(personalizationEngineProvider).context(profile);
});

final backupRepositoryProvider = Provider<BackupRepository?>((ref) => null);
