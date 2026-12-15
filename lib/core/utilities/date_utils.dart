final class AppDateUtils {
  const AppDateUtils._();

  static DateTime startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime endOfDay(DateTime value) => startOfDay(
    value,
  ).add(const Duration(days: 1)).subtract(const Duration(microseconds: 1));

  static bool isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
