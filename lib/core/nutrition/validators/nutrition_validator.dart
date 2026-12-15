import '../../knowledge/nutrition/nutrition_food_policy.dart';
import '../models/nutrition_models.dart';

final class NutritionValidator {
  const NutritionValidator();

  void quantity(double quantity) {
    if (quantity <= 0 || quantity.isNaN || quantity.isInfinite) {
      throw ArgumentError('Quantity must be a positive finite value');
    }
    if (quantity > 20) {
      throw ArgumentError('Quantity is outside supported manual logging range');
    }
  }

  void foodName(String foodName) {
    if (foodName.trim().isEmpty) {
      throw ArgumentError('Food name is required');
    }
    if (!NutritionFoodPolicy.isAllowedFoodName(foodName)) {
      final alternatives = NutritionFoodPolicy.safeAlternativesFor(foodName);
      throw ArgumentError(
        'Food is not allowed by Nutrition Knowledge policy. Use ${alternatives.join(', ')}.',
      );
    }
  }

  void macros(MacroSummary macros) {
    final values = <double>[
      macros.calories,
      macros.proteinG,
      macros.carbsG,
      macros.fatG,
    ];
    if (values.any((value) => value < 0 || value.isNaN || value.isInfinite)) {
      throw ArgumentError('Macros must be non-negative finite values');
    }
    if (macros.calories > 5000 ||
        macros.proteinG > 300 ||
        macros.carbsG > 700 ||
        macros.fatG > 250) {
      throw ArgumentError('Macros are outside a plausible single entry range');
    }
    if (macros.calories > 0 && macros.macroCalories > macros.calories * 1.35) {
      throw ArgumentError('Macro grams exceed the stated calories');
    }
  }

  void mealLog(MealLog log) {
    if (log.localDate.trim().isEmpty) {
      throw ArgumentError('Local date is required');
    }
    foodName(log.foodName);
    quantity(log.quantity);
    if (log.quantityUnit.trim().isEmpty) {
      throw ArgumentError('Quantity unit is required');
    }
    macros(log.macros);
  }
}
