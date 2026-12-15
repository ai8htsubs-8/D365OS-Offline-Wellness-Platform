import '../database/models/model_helpers.dart';
import '../database/models/security_profile_model.dart';
import '../database/repositories/security_profile_repository.dart';
import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import 'pin_hasher.dart';

final class PinAuthService {
  const PinAuthService({required this.repository, required this.hasher});

  final SecurityProfileRepository repository;
  final PinHasher hasher;

  Future<Result<void>> createPin(String pin) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      return const Result<void>.failure(
        ValidationFailure(message: 'PIN must be exactly 6 digits'),
      );
    }
    final salt = hasher.generateSalt();
    final hash = hasher.hashPin(pin: pin, salt: salt);
    final profile = SecurityProfileModel.create(
      pinHash: hash,
      pinSalt: salt,
      pinSetAt: utcNowIso(),
      autoLockSeconds: 300,
    );
    await repository.save(profile);
    return const Result<void>.success(null);
  }

  Future<bool> verifyPin(String pin) async {
    final profile = await repository.getActiveProfile();
    final hash = profile?.pinHash;
    final salt = profile?.pinSalt;
    if (profile == null || hash == null || salt == null) {
      return false;
    }
    final valid = hasher.verifyPin(pin: pin, salt: salt, hash: hash);
    await repository.update(
      profile.copyWith(
        failedAttempts: valid ? 0 : profile.failedAttempts + 1,
        updatedAt: utcNowIso(),
      ),
    );
    return valid;
  }

  Future<Result<void>> resetFoundation() async {
    final profile = await repository.getActiveProfile();
    if (profile == null) {
      return const Result<void>.success(null);
    }
    await repository.update(
      profile.copyWith(
        clearPin: true,
        failedAttempts: 0,
        updatedAt: utcNowIso(),
      ),
    );
    return const Result<void>.success(null);
  }
}
