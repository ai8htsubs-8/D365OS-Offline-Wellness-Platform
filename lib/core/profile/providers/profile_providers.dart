import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/dependency_providers.dart';
import '../migration/profile_migration_service.dart';
import '../models/profile_models.dart';
import '../personalization/personalization_engine_service.dart';
import '../repositories/user_profile_repository.dart';
import '../services/profile_setup_coordinator.dart';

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
