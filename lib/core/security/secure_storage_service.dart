import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../exceptions/failure.dart';
import '../exceptions/result.dart';

abstract interface class SecureStorageBackend {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

final class FlutterSecureStorageBackend implements SecureStorageBackend {
  FlutterSecureStorageBackend([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

final class MemorySecureStorageBackend implements SecureStorageBackend {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}

final class SecureStorageService {
  const SecureStorageService({required this.backend});

  final SecureStorageBackend backend;

  Future<Result<String?>> read(String key) async {
    try {
      return Result<String?>.success(await backend.read(key));
    } on Object catch (error) {
      return Result<String?>.failure(
        StorageFailure(message: 'Secure storage read failed', cause: error),
      );
    }
  }

  Future<Result<void>> write(String key, String value) async {
    try {
      await backend.write(key, value);
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        StorageFailure(message: 'Secure storage write failed', cause: error),
      );
    }
  }

  Future<Result<void>> delete(String key) async {
    try {
      await backend.delete(key);
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        StorageFailure(message: 'Secure storage delete failed', cause: error),
      );
    }
  }
}
