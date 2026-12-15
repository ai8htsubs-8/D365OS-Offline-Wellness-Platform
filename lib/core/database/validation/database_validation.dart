import '../enums/database_enums.dart';

final class DatabaseValidation {
  const DatabaseValidation._();

  static bool nonEmptyTitle(String value) => value.trim().isNotEmpty;

  static bool positiveNumber(num value) => value > 0;

  static bool isIsoUtcTimestamp(String value) {
    final parsed = DateTime.tryParse(value);
    return parsed != null && value.endsWith('Z');
  }

  static bool isLocalDate(String value) =>
      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value);

  static T parseEnum<T extends Enum>(
    Iterable<T> values,
    String value,
    T fallback,
  ) {
    return enumFromName(values, value, fallback);
  }
}
