import '../exceptions/app_exception.dart';

final class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
