import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import 'pin_hasher.dart';
import 'secure_storage_service.dart';

final class PinManager {
  const PinManager({required this.storage, required this.hasher});

  static const String _pinSaltKey = 'security.pin.salt';
  static const String _pinHashKey = 'security.pin.hash';

  final SecureStorageService storage;
  final PinHasher hasher;

  Future<Result<void>> setPin(String pin) async {
    if (pin.length < 4) {
      return const Result<void>.failure(
        ValidationFailure(message: 'PIN must contain at least 4 digits'),
      );
    }
    final salt = hasher.generateSalt();
    final hash = hasher.hashPin(pin: pin, salt: salt);
    final saltResult = await storage.write(_pinSaltKey, salt);
    if (saltResult.isFailure) {
      return Result<void>.failure(saltResult.failureOrNull!);
    }
    return storage.write(_pinHashKey, hash);
  }

  Future<Result<bool>> hasPin() async {
    final hash = await storage.read(_pinHashKey);
    if (hash.isFailure) {
      return Result<bool>.failure(hash.failureOrNull!);
    }
    return Result<bool>.success(hash.valueOrNull != null);
  }

  Future<Result<bool>> verifyPin(String pin) async {
    final saltResult = await storage.read(_pinSaltKey);
    final hashResult = await storage.read(_pinHashKey);
    if (saltResult.isFailure) {
      return Result<bool>.failure(saltResult.failureOrNull!);
    }
    if (hashResult.isFailure) {
      return Result<bool>.failure(hashResult.failureOrNull!);
    }
    final salt = saltResult.valueOrNull;
    final hash = hashResult.valueOrNull;
    if (salt == null || hash == null) {
      return const Result<bool>.failure(
        SecurityFailure(message: 'PIN has not been configured'),
      );
    }
    return Result<bool>.success(
      hasher.verifyPin(pin: pin, salt: salt, hash: hash),
    );
  }

  Future<Result<void>> clearPin() async {
    final saltResult = await storage.delete(_pinSaltKey);
    if (saltResult.isFailure) {
      return Result<void>.failure(saltResult.failureOrNull!);
    }
    return storage.delete(_pinHashKey);
  }
}
