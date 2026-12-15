import '../models/visualization_models.dart';

final class VisualizationCalculator {
  const VisualizationCalculator._();

  static double clampPercent(num? value) {
    if (value == null || value.isNaN) {
      return 0;
    }
    return value.toDouble().clamp(0, 1).toDouble();
  }

  static double scorePercent(num? score) {
    if (score == null || score.isNaN) {
      return 0;
    }
    return clampPercent(score / 100);
  }

  static VisualizationSeverity severityForScore(num? score) {
    if (score == null || score.isNaN) {
      return VisualizationSeverity.neutral;
    }
    final value = score.toDouble().clamp(0, 100);
    if (value >= 85) {
      return VisualizationSeverity.success;
    }
    if (value >= 70) {
      return VisualizationSeverity.stable;
    }
    if (value >= 50) {
      return VisualizationSeverity.caution;
    }
    if (value >= 30) {
      return VisualizationSeverity.warning;
    }
    return VisualizationSeverity.critical;
  }

  static VisualizationSeverity severityForPercent(num? percent) {
    if (percent == null || percent.isNaN) {
      return VisualizationSeverity.neutral;
    }
    return severityForScore(clampPercent(percent) * 100);
  }

  static String scoreLabel(num? score) {
    if (score == null || score.isNaN) {
      return 'Pending';
    }
    return '${score.toDouble().clamp(0, 100).round()}%';
  }

  static String percentLabel(num? percent) {
    return '${(clampPercent(percent) * 100).round()}%';
  }
}
