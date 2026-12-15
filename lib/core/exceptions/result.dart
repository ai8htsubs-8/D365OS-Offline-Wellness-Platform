import 'failure.dart';

sealed class Result<T> {
  const Result();

  const factory Result.success(T value) = Success<T>;
  const factory Result.failure(Failure failure) = FailureResult<T>;

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is FailureResult<T>;

  T? get valueOrNull {
    final current = this;
    return current is Success<T> ? current.value : null;
  }

  Failure? get failureOrNull {
    final current = this;
    return current is FailureResult<T> ? current.failure : null;
  }

  R when<R>({
    required R Function(T value) success,
    required R Function(Failure failure) failure,
  }) {
    final current = this;
    if (current is Success<T>) {
      return success(current.value);
    }
    if (current is FailureResult<T>) {
      return failure(current.failure);
    }
    throw StateError('Unhandled Result subtype: $runtimeType');
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}
