import 'package:sqflite/sqflite.dart';

import '../exceptions/failure.dart';
import '../exceptions/result.dart';

abstract interface class DatabaseService {
  bool get isOpen;
  Database? get database;
  Future<Result<void>> open({required String path, required int version});
  Future<Result<void>> close();
}

final class SqfliteDatabaseService implements DatabaseService {
  Database? _database;

  @override
  bool get isOpen => _database?.isOpen ?? false;

  @override
  Database? get database => _database;

  @override
  Future<Result<void>> open({
    required String path,
    required int version,
  }) async {
    try {
      _database = await openDatabase(path, version: version);
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        DatabaseFailure(message: 'Unable to open local database', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> close() async {
    try {
      await _database?.close();
      _database = null;
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        DatabaseFailure(
          message: 'Unable to close local database',
          cause: error,
        ),
      );
    }
  }
}
