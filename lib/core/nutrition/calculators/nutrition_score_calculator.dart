import 'dart:math' as math;

import '../models/nutrition_models.dart';

final class NutritionScoreCalculator {
  const NutritionScoreCalculator();

  double completion(double actual, double target) {
    if (target <= 0) {
      return 0;
    }
    return (actual / target).clamp(0, 1).toDouble();
  }

  double score({
    required MacroSummary macros,
    required NutritionTarget target,
    required int mealCount,
  }) {
    final proteinScore = completion(macros.proteinG, target.proteinG);
    final calorieScore = _calorieScore(macros.calories, target.calories);
    final mealScore = completion(mealCount.toDouble(), target.meals.toDouble());
    final carbScore = _softMacroScore(macros.carbsG, target.carbsG);
    final fatScore = _softMacroScore(macros.fatG, target.fatG);
    final value =
        (proteinScore * 35) +
        (calorieScore * 25) +
        (mealScore * 20) +
        (carbScore * 10) +
        (fatScore * 10);
    return value.clamp(0, 100).toDouble();
  }

  double _calorieScore(double actual, double target) {
    if (target <= 0 || actual <= 0) {
      return 0;
    }
    if (actual <= target) {
      return actual / target;
    }
    final excessRatio = (actual - target) / math.max(target, 1);
    return (1 - excessRatio).clamp(0, 1).toDouble();
  }

  double _softMacroScore(double actual, double target) {
    if (target <= 0 || actual <= 0) {
      return 0;
    }
    final ratio = actual / target;
    if (ratio <= 1) {
      return ratio;
    }
    return (1 - ((ratio - 1) * 0.5)).clamp(0, 1).toDouble();
  }
}
