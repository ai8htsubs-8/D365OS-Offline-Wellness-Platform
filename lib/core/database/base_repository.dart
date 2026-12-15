import '../exceptions/failure.dart';
import '../exceptions/result.dart';

abstract interface class Repository {}

abstract class BaseRepository implements Repository {
  const BaseRepository();

  Future<Result<T>> guard<T>(Future<T> Function() operation) async {
    try {
      return Result<T>.success(await operation());
    } on Object catch (error) {
      return Result<T>.failure(
        StorageFailure(message: 'Repository operation failed', cause: error),
      );
    }
  }
}
