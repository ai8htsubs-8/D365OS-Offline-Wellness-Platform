final class ValidationUtilities {
  const ValidationUtilities._();

  static bool isBlank(String? value) => value == null || value.trim().isEmpty;

  static bool isPinCandidate(String value) {
    return RegExp(r'^\d{4,12}$').hasMatch(value);
  }

  static bool isPositive(num value) => value > 0;
}
