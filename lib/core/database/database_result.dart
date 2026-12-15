import '../exceptions/failure.dart';

sealed class DatabaseResult<T> {
  const DatabaseResult();

  const factory DatabaseResult.success(T value) = DatabaseSuccess<T>;
  const factory DatabaseResult.failure(DatabaseFailure failure) =
      DatabaseFailureResult<T>;
}

final class DatabaseSuccess<T> extends DatabaseResult<T> {
  const DatabaseSuccess(this.value);

  final T value;
}

final class DatabaseFailureResult<T> extends DatabaseResult<T> {
  const DatabaseFailureResult(this.failure);

  final DatabaseFailure failure;
}
