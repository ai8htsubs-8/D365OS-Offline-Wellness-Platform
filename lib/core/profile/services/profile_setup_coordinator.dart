import '../../database/models/audit_log_model.dart';
import '../../database/repositories/audit_log_repository.dart';
import '../models/profile_models.dart';
import '../repositories/user_profile_repository.dart';
import '../validators/profile_validator.dart';

final class ProfileSetupCoordinator {
  const ProfileSetupCoordinator({
    required this.repository,
    this.validator = const ProfileValidator(),
    this.auditRepository,
  });
  final UserProfileRepository repository;
  final ProfileValidator validator;
  final AuditLogRepository? auditRepository;

  Future<UserProfile> save(UserProfile profile) async {
    final result = validator.validate(profile);
    if (result.isInvalid) {
      throw ArgumentError(result.issues.map((e) => e.message).join(' '));
    }
    final saved = await repository.save(
      profile.copyWith(profileComplete: true),
    );
    await _audit(saved, complete: true);
    return saved;
  }

  Future<UserProfile> saveProgress(UserProfile profile) async {
    final saved = await repository.save(profile);
    await _audit(saved, complete: false);
    return saved;
  }

  Future<void> _audit(UserProfile profile, {required bool complete}) async {
    final audit = auditRepository;
    if (audit == null) return;
    await audit.create(
      AuditLogModel.create(
        eventType: complete ? 'profile_completed' : 'profile_updated',
        entityType: 'user_profile',
        entityId: profile.id,
        message: complete ? 'Profile completed' : 'Profile preferences updated',
        metadataJson:
            '{"moduleCount":${profile.healthModules.length + profile.appearanceModules.length}}',
      ),
    );
  }
}
