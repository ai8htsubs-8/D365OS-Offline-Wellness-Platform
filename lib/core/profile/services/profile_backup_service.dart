import '../models/profile_models.dart';
import '../repositories/user_profile_repository.dart';

/// Local-only profile backup adapter. The caller owns the encrypted file boundary.
final class ProfileBackupService {
  const ProfileBackupService(this.repository);
  final UserProfileRepository repository;

  Future<Map<String, Object?>> exportProfile() async {
    final profile = await repository.getActive();
    if (profile == null) return <String, Object?>{};
    return <String, Object?>{'schemaVersion': 1, 'profile': profile.toJson()};
  }

  Future<UserProfile?> restoreProfile(Map<String, Object?> payload) async {
    final raw = payload['profile'];
    if (raw is! Map) return null;
    final profile = UserProfile.fromJson(
      raw.map((key, value) => MapEntry(key.toString(), value)),
    );
    final saved = await repository.save(profile);
    return saved;
  }
}
