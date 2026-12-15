final class TimeUtilities {
  const TimeUtilities._();

  static Duration minutes(int value) => Duration(minutes: value);

  static String twoDigits(int value) => value.toString().padLeft(2, '0');

  static String formatDuration(Duration duration) {
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    return '$hours:$minutes';
  }
}
