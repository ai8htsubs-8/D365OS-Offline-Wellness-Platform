import '../../database/enums/database_enums.dart';

enum FoodCategory {
  protein,
  complexCarbs,
  healthyFat,
  vegetable,
  fruit,
  snack,
  beverage,
  supplement,
  recoveryFood,
}

final class MacroSummary {
  const MacroSummary({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  static const zero = MacroSummary(
    calories: 0,
    proteinG: 0,
    carbsG: 0,
    fatG: 0,
  );

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;

  double get macroCalories => (proteinG * 4) + (carbsG * 4) + (fatG * 9);

  MacroSummary scale(double quantity) {
    return MacroSummary(
      calories: calories * quantity,
      proteinG: proteinG * quantity,
      carbsG: carbsG * quantity,
      fatG: fatG * quantity,
    );
  }

  MacroSummary operator +(MacroSummary other) {
    return MacroSummary(
      calories: calories + other.calories,
      proteinG: proteinG + other.proteinG,
      carbsG: carbsG + other.carbsG,
      fatG: fatG + other.fatG,
    );
  }
}

final class FoodDefinition {
  const FoodDefinition({
    required this.identifier,
    required this.name,
    required this.category,
    required this.servingSize,
    required this.servingUnit,
    required this.macrosPerServing,
    this.quickLog = false,
    this.tags = const <String>[],
  });

  final String identifier;
  final String name;
  final FoodCategory category;
  final double servingSize;
  final String servingUnit;
  final MacroSummary macrosPerServing;
  final bool quickLog;
  final List<String> tags;

  MacroSummary macrosForQuantity(double quantity) {
    return macrosPerServing.scale(quantity);
  }
}

final class MealDefinition {
  const MealDefinition({
    required this.title,
    required this.mealType,
    required this.foods,
    this.description,
  });

  final String title;
  final MealType mealType;
  final List<FoodDefinition> foods;
  final String? description;

  MacroSummary get macros {
    return foods.fold<MacroSummary>(
      MacroSummary.zero,
      (sum, food) => sum + food.macrosPerServing,
    );
  }
}

final class MealTemplate {
  const MealTemplate({
    required this.identifier,
    required this.title,
    required this.description,
    required this.meals,
    required this.recommendedFor,
    required this.target,
  });

  final String identifier;
  final String title;
  final String description;
  final List<MealDefinition> meals;
  final List<String> recommendedFor;
  final NutritionTarget target;
}

final class MealInstance {
  const MealInstance({
    required this.localDate,
    required this.template,
    required this.generatedAt,
  });

  final String localDate;
  final MealTemplate template;
  final DateTime generatedAt;
}

final class MealLog {
  const MealLog({
    this.id,
    required this.localDate,
    required this.mealType,
    required this.foodName,
    required this.quantity,
    required this.quantityUnit,
    required this.macros,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String localDate;
  final MealType mealType;
  final String foodName;
  final double quantity;
  final String quantityUnit;
  final MacroSummary macros;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  double get calories => macros.calories;
  double get proteinG => macros.proteinG;
  double get carbsG => macros.carbsG;
  double get fatG => macros.fatG;

  MealLog copyWith({
    int? id,
    String? localDate,
    MealType? mealType,
    String? foodName,
    double? quantity,
    String? quantityUnit,
    MacroSummary? macros,
    String? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return MealLog(
      id: id ?? this.id,
      localDate: localDate ?? this.localDate,
      mealType: mealType ?? this.mealType,
      foodName: foodName ?? this.foodName,
      quantity: quantity ?? this.quantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      macros: macros ?? this.macros,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

final class NutritionTarget {
  const NutritionTarget({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.meals,
    required this.waterMl,
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final int meals;
  final int waterMl;
}

final class NutritionRecommendation {
  const NutritionRecommendation({
    required this.title,
    required this.message,
    this.priority = 1,
  });

  final String title;
  final String message;
  final int priority;
}

final class NutritionWarning {
  const NutritionWarning({required this.title, required this.message});

  final String title;
  final String message;
}

final class HydrationRecommendation {
  const HydrationRecommendation({
    required this.title,
    required this.message,
    required this.targetWaterMl,
  });

  final String title;
  final String message;
  final int targetWaterMl;
}

final class NutritionSummary {
  const NutritionSummary({
    required this.localDate,
    required this.logs,
    required this.macros,
    required this.target,
    required this.mealCount,
    required this.score,
    required this.proteinCompletionPercent,
    required this.calorieCompletionPercent,
    required this.hydrationRecommendation,
    required this.recommendations,
    required this.warnings,
    this.template,
  });

  final String localDate;
  final List<MealLog> logs;
  final MacroSummary macros;
  final NutritionTarget target;
  final int mealCount;
  final double score;
  final double proteinCompletionPercent;
  final double calorieCompletionPercent;
  final HydrationRecommendation hydrationRecommendation;
  final List<NutritionRecommendation> recommendations;
  final List<NutritionWarning> warnings;
  final MealTemplate? template;
}
