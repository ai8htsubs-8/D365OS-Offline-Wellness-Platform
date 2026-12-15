import '../calculators/visualization_calculator.dart';

final class VisualizationValidator {
  const VisualizationValidator._();

  static double percent(num? value) {
    return VisualizationCalculator.clampPercent(value);
  }

  static double score(num? value) {
    if (value == null || value.isNaN) {
      return 0;
    }
    return value.toDouble().clamp(0, 100).toDouble();
  }

  static String displayText(String? value, {String fallback = 'Pending'}) {
    final text = value?.trim();
    if (text == null || text.isEmpty) {
      return fallback;
    }
    return text;
  }
}
