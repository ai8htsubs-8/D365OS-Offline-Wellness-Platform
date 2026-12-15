import '../../database/enums/database_enums.dart';
import '../knowledge/food_knowledge_base.dart';
import '../models/nutrition_models.dart';

final class NutritionMealTemplates {
  const NutritionMealTemplates._();

  static List<MealTemplate> get all => <MealTemplate>[
    _fatLoss,
    _muscleGain,
    _maintenance,
    _recovery,
    _officeDay,
    _travelDay,
    _weekend,
    _restDay,
    _highActivityDay,
  ];

  static MealTemplate byIdentifier(String identifier) {
    return all.firstWhere(
      (template) => template.identifier == identifier,
      orElse: () => throw ArgumentError('Unknown meal template: $identifier'),
    );
  }

  static MealTemplate byTitle(String title) {
    final normalized = title.toLowerCase();
    return all.firstWhere(
      (template) => template.title.toLowerCase() == normalized,
      orElse: () => throw ArgumentError('Unknown meal template: $title'),
    );
  }
}

final _fatLoss = MealTemplate(
  identifier: 'fat_loss',
  title: 'Fat Loss',
  description: 'Lean protein, vegetables, controlled complex carbohydrates.',
  recommendedFor: const <String>['fat loss', 'discipline', 'office'],
  target: const NutritionTarget(
    calories: 1900,
    proteinG: 140,
    carbsG: 170,
    fatG: 55,
    meals: 4,
    waterMl: 3200,
  ),
  meals: <MealDefinition>[
    _meal('Protein breakfast', MealType.breakfast, <String>['Eggs', 'Oats']),
    _meal('Lean lunch', MealType.lunch, <String>[
      'Chicken',
      'Brown Rice',
      'Leafy Greens',
    ]),
    _meal('Snack', MealType.snack, <String>['Sprouts']),
    _meal('Dinner', MealType.dinner, <String>['Fish', 'Boiled Vegetables']),
  ],
);

final _muscleGain = MealTemplate(
  identifier: 'muscle_gain',
  title: 'Muscle Gain',
  description: 'Higher protein and enough carbohydrates to support training.',
  recommendedFor: const <String>['strength', 'workout', 'muscle'],
  target: const NutritionTarget(
    calories: 2600,
    proteinG: 165,
    carbsG: 300,
    fatG: 75,
    meals: 5,
    waterMl: 3500,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Eggs', 'Oats', 'Milk']),
    _meal('Lunch', MealType.lunch, <String>[
      'Chicken Curry',
      'Rice',
      'Vegetable Curry',
    ]),
    _meal('Workout support', MealType.snack, <String>['Protein Shake']),
    _meal('Dinner', MealType.dinner, <String>['Paneer', 'Chapati']),
  ],
);

final _maintenance = MealTemplate(
  identifier: 'maintenance',
  title: 'Maintenance',
  description: 'Balanced meals for stable execution and recovery.',
  recommendedFor: const <String>['maintenance', 'baseline'],
  target: const NutritionTarget(
    calories: 2200,
    proteinG: 120,
    carbsG: 230,
    fatG: 70,
    meals: 4,
    waterMl: 3000,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Idli', 'Sambar']),
    _meal('Lunch', MealType.lunch, <String>['Dal', 'Rice', 'Leafy Greens']),
    _meal('Snack', MealType.snack, <String>['Apple', 'Almonds']),
    _meal('Dinner', MealType.dinner, <String>['Fish', 'Vegetable Curry']),
  ],
);

final _recovery = MealTemplate(
  identifier: 'recovery',
  title: 'Recovery',
  description:
      'Gentle protein, hydration support, and digestion-friendly meals.',
  recommendedFor: const <String>['recovery', 'sleep', 'light'],
  target: const NutritionTarget(
    calories: 2100,
    proteinG: 125,
    carbsG: 230,
    fatG: 60,
    meals: 4,
    waterMl: 3400,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Pesarattu']),
    _meal('Lunch', MealType.lunch, <String>[
      'Gongura Pappu',
      'Brown Rice',
      'Boiled Vegetables',
    ]),
    _meal('Recovery snack', MealType.snack, <String>[
      'Banana',
      'Protein Shake',
    ]),
    _meal('Dinner', MealType.dinner, <String>[
      'Andhra Fish Curry',
      'Leafy Greens',
    ]),
  ],
);

final _officeDay = MealTemplate(
  identifier: 'office_day',
  title: 'Office Day',
  description: 'Portable meals that reduce decision fatigue during work.',
  recommendedFor: const <String>['office', 'routine'],
  target: const NutritionTarget(
    calories: 2100,
    proteinG: 125,
    carbsG: 220,
    fatG: 65,
    meals: 4,
    waterMl: 3000,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Poha', 'Milk']),
    _meal('Lunch', MealType.lunch, <String>['Chicken', 'Roti']),
    _meal('Tea support', MealType.tea, <String>['Milk', 'Almonds']),
    _meal('Dinner', MealType.dinner, <String>['Dal', 'Vegetable Curry']),
  ],
);

final _travelDay = MealTemplate(
  identifier: 'travel_day',
  title: 'Travel Day',
  description: 'Simple portable foods for consistency away from home.',
  recommendedFor: const <String>['travel', 'portable'],
  target: const NutritionTarget(
    calories: 2150,
    proteinG: 120,
    carbsG: 250,
    fatG: 60,
    meals: 4,
    waterMl: 3200,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Upma']),
    _meal('Lunch', MealType.lunch, <String>['Lemon Rice', 'Eggs']),
    _meal('Snack', MealType.snack, <String>['Peanuts', 'Orange']),
    _meal('Dinner', MealType.dinner, <String>['Paneer', 'Chapati']),
  ],
);

final _weekend = MealTemplate(
  identifier: 'weekend',
  title: 'Weekend',
  description: 'Flexible South Indian pattern that still protects protein.',
  recommendedFor: const <String>['weekend', 'home'],
  target: const NutritionTarget(
    calories: 2300,
    proteinG: 130,
    carbsG: 260,
    fatG: 70,
    meals: 4,
    waterMl: 3000,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Dosa', 'Sambar']),
    _meal('Lunch', MealType.lunch, <String>['Chicken Curry', 'Rice']),
    _meal('Snack', MealType.snack, <String>['Banana', 'Peanuts']),
    _meal('Dinner', MealType.dinner, <String>['Fish', 'Leafy Greens']),
  ],
);

final _restDay = MealTemplate(
  identifier: 'rest_day',
  title: 'Rest Day',
  description: 'Moderate energy intake with protein and recovery foods.',
  recommendedFor: const <String>['rest', 'recovery'],
  target: const NutritionTarget(
    calories: 2000,
    proteinG: 120,
    carbsG: 190,
    fatG: 65,
    meals: 4,
    waterMl: 3000,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Oats', 'Milk']),
    _meal('Lunch', MealType.lunch, <String>['Dal', 'Brown Rice']),
    _meal('Snack', MealType.snack, <String>['Sprouts']),
    _meal('Dinner', MealType.dinner, <String>['Boiled Vegetables', 'Paneer']),
  ],
);

final _highActivityDay = MealTemplate(
  identifier: 'high_activity_day',
  title: 'High Activity Day',
  description:
      'Higher protein, carbohydrates, and hydration for training days.',
  recommendedFor: const <String>['high activity', 'workout', 'steps'],
  target: const NutritionTarget(
    calories: 2700,
    proteinG: 170,
    carbsG: 320,
    fatG: 75,
    meals: 5,
    waterMl: 3800,
  ),
  meals: <MealDefinition>[
    _meal('Breakfast', MealType.breakfast, <String>['Eggs', 'Rice']),
    _meal('Lunch', MealType.lunch, <String>[
      'Chicken',
      'Brown Rice',
      'Vegetable Curry',
    ]),
    _meal('Pre-workout', MealType.snack, <String>['Banana']),
    _meal('Post-workout', MealType.snack, <String>['Protein Shake']),
    _meal('Dinner', MealType.dinner, <String>['Fish', 'Chapati']),
  ],
);

MealDefinition _meal(String title, MealType mealType, List<String> foods) {
  return MealDefinition(
    title: title,
    mealType: mealType,
    foods: foods.map(NutritionFoodKnowledgeBase.byName).toList(growable: false),
  );
}
