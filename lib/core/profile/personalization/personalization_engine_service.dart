import '../models/profile_models.dart';
import '../../exercise/models/exercise_models.dart';
import '../../nutrition/models/nutrition_models.dart';

final class PersonalizationEngineService {
  const PersonalizationEngineService();
  PersonalizationContext context(UserProfile profile) =>
      PersonalizationContext(profile: profile);

  bool allowsFood(UserProfile profile, FoodDefinition food) {
    final context = this.context(profile);
    if (context.excludesFood(food.name)) return false;
    final id = food.identifier.toLowerCase();
    final tags = <String>{...food.tags.map((tag) => tag.toLowerCase()), id};
    final animal = tags.any(_animalFoodTags.contains);
    final egg = tags.any(_eggFoodTags.contains);
    final dairy = tags.any(_dairyFoodTags.contains);
    return switch (profile.nutritionPreference) {
      NutritionPreference.vegetarian => !animal && !egg,
      NutritionPreference.eggetarian => !animal,
      NutritionPreference.vegan => !animal && !egg && !dairy,
      NutritionPreference.nonVegetarian => true,
      NutritionPreference.custom => true,
    };
  }

  bool allowsExercise(UserProfile profile, ExerciseDefinition exercise) {
    final noEquipment =
        profile.exerciseEnvironment == ExerciseEnvironment.noEquipment ||
        profile.equipment.isEmpty ||
        profile.equipment.contains(ExerciseEquipment.none);
    if (!noEquipment) return true;
    return _noEquipmentExerciseIds.contains(exercise.identifier);
  }

  static const Set<String> _animalFoodTags = <String>{
    'chicken',
    'chicken_curry',
    'fish',
    'andhra_fish_curry',
    'mutton',
    'meat',
    'poultry',
    'seafood',
  };
  static const Set<String> _eggFoodTags = <String>{'eggs', 'egg'};
  static const Set<String> _dairyFoodTags = <String>{
    'milk',
    'paneer',
    'cheese',
    'yogurt',
    'curd',
    'protein_shake',
  };
  static const Set<String> _noEquipmentExerciseIds = <String>{
    'walking',
    'jogging',
    'pushups',
    'squats',
    'lunges',
    'plank',
    'dead_bug',
    'glute_bridge',
    'russian_twist',
    'mountain_climber',
    'burpees',
    'stretching',
    'mobility',
  };

  PersonalizationDecision allowsSmoking(UserProfile profile) =>
      profile.smokingEnabled &&
          profile.healthModules.contains(HealthModule.smoking)
      ? const PersonalizationDecision(
          allowed: true,
          reason: 'Smoking tracking is enabled.',
        )
      : const PersonalizationDecision(
          allowed: false,
          reason: 'Smoking tracking is disabled for this profile.',
        );
  PersonalizationDecision allowsAppearance(
    UserProfile profile,
    AppearanceModule module,
  ) => profile.appearanceModules.contains(module)
      ? const PersonalizationDecision(
          allowed: true,
          reason: 'Appearance module is enabled.',
        )
      : const PersonalizationDecision(
          allowed: false,
          reason: 'Appearance module is disabled for this profile.',
        );
  PersonalizationDecision allowsWorkout(UserProfile profile) =>
      profile.healthModules.contains(HealthModule.workouts)
      ? const PersonalizationDecision(
          allowed: true,
          reason: 'Workout module is enabled.',
        )
      : const PersonalizationDecision(
          allowed: false,
          reason: 'Workout module is disabled for this profile.',
        );
  PersonalizationDecision allowsNotification(
    UserProfile profile,
    NotificationCategory category,
  ) =>
      profile.notificationsEnabled &&
          profile.notificationCategories.contains(category)
      ? const PersonalizationDecision(
          allowed: true,
          reason: 'Reminder category is enabled.',
        )
      : const PersonalizationDecision(
          allowed: false,
          reason: 'Reminder category is disabled for this profile.',
        );
}
