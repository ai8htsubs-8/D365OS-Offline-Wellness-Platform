import '../../knowledge/nutrition/nutrition_food_policy.dart';
import '../models/nutrition_models.dart';

final class NutritionRecommendationGenerator {
  const NutritionRecommendationGenerator();

  List<NutritionWarning> warnings({
    required MacroSummary macros,
    required NutritionTarget target,
    required int mealCount,
  }) {
    final warnings = <NutritionWarning>[];
    if (mealCount == 0) {
      warnings.add(
        const NutritionWarning(
          title: 'No meals logged',
          message:
              'Nutrition support is unknown until at least one meal is logged.',
        ),
      );
    }
    if (target.proteinG > 0 && macros.proteinG / target.proteinG < 0.35) {
      warnings.add(
        const NutritionWarning(
          title: 'Protein behind',
          message: 'Protein is behind the recovery and transformation target.',
        ),
      );
    }
    if (target.calories > 0 && macros.calories > target.calories * 1.25) {
      warnings.add(
        const NutritionWarning(
          title: 'Calories above support range',
          message: 'Today is above the configured calorie support range.',
        ),
      );
    }
    return List<NutritionWarning>.unmodifiable(warnings);
  }

  List<NutritionRecommendation> recommendations({
    required MacroSummary macros,
    required NutritionTarget target,
    required bool completedWorkout,
    required MealTemplate template,
  }) {
    final recommendations = <NutritionRecommendation>[];
    if (macros.proteinG < target.proteinG) {
      recommendations.add(
        NutritionRecommendation(
          title: 'Protein support',
          message:
              'Add protein from ${NutritionFoodPolicy.defaultAlternatives.take(3).join(', ')} to support recovery and mission execution.',
          priority: 1,
        ),
      );
    }
    if (completedWorkout) {
      recommendations.add(
        const NutritionRecommendation(
          title: 'Post-workout protein',
          message:
              'Add a protein-focused meal or shake after today\'s workout.',
          priority: 0,
        ),
      );
    }
    if (macros.calories < target.calories * 0.45) {
      recommendations.add(
        NutritionRecommendation(
          title: 'Meal template',
          message:
              'Use the ${template.title} template to complete today\'s nutrition support.',
          priority: 2,
        ),
      );
    }
    recommendations.sort(
      (left, right) => left.priority.compareTo(right.priority),
    );
    return List<NutritionRecommendation>.unmodifiable(recommendations);
  }

  HydrationRecommendation hydration({
    required MacroSummary macros,
    required NutritionTarget target,
  }) {
    final extra = macros.proteinG >= 140
        ? 400
        : macros.proteinG >= 100
        ? 250
        : 0;
    final targetWater = target.waterMl + extra;
    return HydrationRecommendation(
      title: 'Hydration relationship',
      message:
          'Aim for $targetWater ml water today so protein, training, and recovery stay supported.',
      targetWaterMl: targetWater,
    );
  }
}
