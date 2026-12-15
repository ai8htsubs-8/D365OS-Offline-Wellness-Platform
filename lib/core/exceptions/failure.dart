sealed class Failure {
  const Failure({required this.message, this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() {
    final codeSuffix = code == null ? '' : ' [$code]';
    return '$runtimeType$codeSuffix: $message';
  }
}

final class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code, super.cause});
}

final class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code, super.cause});
}

final class SecurityFailure extends Failure {
  const SecurityFailure({required super.message, super.code, super.cause});
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure({required super.message, super.code, super.cause});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({required super.message, super.code, super.cause});
}
