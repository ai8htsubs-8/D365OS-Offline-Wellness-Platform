import '../calculators/insights_trend_calculator.dart';
import '../models/insight_models.dart';

final class InsightPatternDetector {
  const InsightPatternDetector({
    this.calculator = const InsightsTrendCalculator(),
  });

  final InsightsTrendCalculator calculator;

  List<InsightPattern> detect(InsightPatternInput input) {
    final patterns = <InsightPattern>[];
    if (_last(input.disciplineScores, 3).length == 3 &&
        _strictlyDeclining(_last(input.disciplineScores, 3))) {
      patterns.add(
        const InsightPattern(
          identifier: 'discipline_declining_3_days',
          category: InsightCategory.discipline,
          severity: InsightSeverity.high,
          trend: InsightTrend.declining,
          message: 'Discipline has declined for three consecutive days.',
        ),
      );
    }
    if (_last(input.hydrationScores, 5).length == 5 &&
        _last(input.hydrationScores, 5).every((item) => item < 50)) {
      patterns.add(
        const InsightPattern(
          identifier: 'hydration_low_5_days',
          category: InsightCategory.health,
          severity: InsightSeverity.high,
          trend: InsightTrend.declining,
          message: 'Hydration has stayed below target for five days.',
        ),
      );
    }
    if (calculator.direction(input.recoveryScores) == InsightTrend.improving) {
      patterns.add(
        const InsightPattern(
          identifier: 'recovery_improving',
          category: InsightCategory.recovery,
          severity: InsightSeverity.info,
          trend: InsightTrend.improving,
          message: 'Recovery is improving across the recent window.',
        ),
      );
    }
    if (_last(input.recoveryScores, 3).length == 3 &&
        _last(input.recoveryScores, 3).every((item) => item < 50)) {
      patterns.add(
        const InsightPattern(
          identifier: 'recovery_consistently_low',
          category: InsightCategory.recovery,
          severity: InsightSeverity.high,
          trend: InsightTrend.declining,
          message: 'Recovery has been consistently low.',
        ),
      );
    }
    if (_last(input.smokingCounts, 3).length == 3 &&
        _strictlyIncreasing(_last(input.smokingCounts, 3))) {
      patterns.add(
        const InsightPattern(
          identifier: 'smoking_increasing',
          category: InsightCategory.smoking,
          severity: InsightSeverity.high,
          trend: InsightTrend.declining,
          message: 'Smoking is increasing across recent logged days.',
        ),
      );
    }
    if (calculator.direction(input.workoutAdherenceScores) ==
        InsightTrend.improving) {
      patterns.add(
        const InsightPattern(
          identifier: 'workout_adherence_improving',
          category: InsightCategory.exercise,
          severity: InsightSeverity.info,
          trend: InsightTrend.improving,
          message: 'Workout adherence is improving.',
        ),
      );
    }
    if (_last(input.movementScores, 3).length == 3 &&
        _last(input.movementScores, 3).every((item) => item < 40)) {
      patterns.add(
        const InsightPattern(
          identifier: 'no_movement_trend',
          category: InsightCategory.exercise,
          severity: InsightSeverity.medium,
          trend: InsightTrend.declining,
          message: 'Movement has stayed below target.',
        ),
      );
    }
    if (calculator.direction(input.nutritionScores) == InsightTrend.improving) {
      patterns.add(
        const InsightPattern(
          identifier: 'nutrition_improving',
          category: InsightCategory.nutrition,
          severity: InsightSeverity.info,
          trend: InsightTrend.improving,
          message: 'Nutrition is improving.',
        ),
      );
    }
    if (input.appearanceScores.isNotEmpty &&
        (input.appearanceScores.last < 50 ||
            calculator.direction(input.appearanceScores) ==
                InsightTrend.declining)) {
      patterns.add(
        const InsightPattern(
          identifier: 'appearance_routines_missed',
          category: InsightCategory.appearance,
          severity: InsightSeverity.medium,
          trend: InsightTrend.declining,
          message: 'Appearance routines appear to be missed repeatedly.',
        ),
      );
    }
    if (_last(input.sleepScores, 3).length == 3 &&
        _strictlyDeclining(_last(input.sleepScores, 3))) {
      patterns.add(
        const InsightPattern(
          identifier: 'sleep_declining',
          category: InsightCategory.health,
          severity: InsightSeverity.medium,
          trend: InsightTrend.declining,
          message: 'Sleep is declining across recent days.',
        ),
      );
    }
    if (_isPlateau(input.transformationScores)) {
      patterns.add(
        const InsightPattern(
          identifier: 'transformation_plateau',
          category: InsightCategory.transformation,
          severity: InsightSeverity.medium,
          trend: InsightTrend.stable,
          message: 'Transformation score is plateauing.',
        ),
      );
    }
    if (calculator.direction(input.journeyConsistencyScores) ==
        InsightTrend.improving) {
      patterns.add(
        const InsightPattern(
          identifier: 'journey_consistency_improving',
          category: InsightCategory.journey,
          severity: InsightSeverity.info,
          trend: InsightTrend.improving,
          message: 'Journey consistency is improving.',
        ),
      );
    }
    return List<InsightPattern>.unmodifiable(patterns);
  }

  List<double> _last(List<double> values, int count) {
    if (values.length <= count) {
      return values;
    }
    return values.sublist(values.length - count);
  }

  bool _strictlyDeclining(List<double> values) {
    for (var i = 1; i < values.length; i++) {
      if (values[i] >= values[i - 1]) {
        return false;
      }
    }
    return values.length > 1;
  }

  bool _strictlyIncreasing(List<double> values) {
    for (var i = 1; i < values.length; i++) {
      if (values[i] <= values[i - 1]) {
        return false;
      }
    }
    return values.length > 1;
  }

  bool _isPlateau(List<double> values) {
    final recent = _last(values, 5);
    if (recent.length < 5) {
      return false;
    }
    final min = recent.reduce((left, right) => left < right ? left : right);
    final max = recent.reduce((left, right) => left > right ? left : right);
    return max - min <= 2;
  }
}
