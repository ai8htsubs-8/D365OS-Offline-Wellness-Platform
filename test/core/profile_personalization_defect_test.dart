import 'package:d365_ritual_os/core/appearance/models/appearance_models.dart';
import 'package:d365_ritual_os/core/appearance/recommendations/appearance_recommendation_generator.dart';
import 'package:d365_ritual_os/core/exercise/templates/exercise_library.dart';
import 'package:d365_ritual_os/core/nutrition/knowledge/food_knowledge_base.dart';
import 'package:d365_ritual_os/core/profile/models/profile_models.dart';
import 'package:d365_ritual_os/core/profile/personalization/personalization_engine_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = PersonalizationEngineService();

  test('diet preferences use structured food identifiers', () {
    final vegetarian = UserProfile(
      preferredName: 'Veg',
      nutritionPreference: NutritionPreference.vegetarian,
    );
    final eggetarian = vegetarian.copyWith(
      nutritionPreference: NutritionPreference.eggetarian,
    );
    final vegan = vegetarian.copyWith(
      nutritionPreference: NutritionPreference.vegan,
    );
    final eggs = NutritionFoodKnowledgeBase.byName('Eggs');
    final chicken = NutritionFoodKnowledgeBase.byName('Chicken');
    final fish = NutritionFoodKnowledgeBase.byName('Fish');
    final milk = NutritionFoodKnowledgeBase.byName('Milk');
    final paneer = NutritionFoodKnowledgeBase.byName('Paneer');
    expect(engine.allowsFood(vegetarian, eggs), isFalse);
    expect(engine.allowsFood(vegetarian, chicken), isFalse);
    expect(engine.allowsFood(vegetarian, fish), isFalse);
    expect(engine.allowsFood(eggetarian, eggs), isTrue);
    expect(engine.allowsFood(eggetarian, chicken), isFalse);
    expect(engine.allowsFood(eggetarian, fish), isFalse);
    expect(engine.allowsFood(vegan, eggs), isFalse);
    expect(engine.allowsFood(vegan, milk), isFalse);
    expect(engine.allowsFood(vegan, paneer), isFalse);
  });

  test('configured curd policy and no-equipment rules remain enforced', () {
    final profile = UserProfile(
      preferredName: 'Local',
      customExclusions: const ['curd', 'yogurt', 'yoghurt'],
      exerciseEnvironment: ExerciseEnvironment.noEquipment,
      equipment: const {ExerciseEquipment.none},
    );
    final context = engine.context(profile);
    expect(context.excludesFood('curd'), isTrue);
    expect(context.excludesFood('yogurt'), isTrue);
    expect(context.excludesFood('yoghurt'), isTrue);
    expect(
      engine.allowsExercise(profile, ExerciseLibrary.byIdentifier('pushups')),
      isTrue,
    );
    expect(
      engine.allowsExercise(
        profile,
        ExerciseLibrary.byIdentifier('bench_press'),
      ),
      isFalse,
    );
    expect(
      engine.allowsExercise(
        profile,
        ExerciseLibrary.byIdentifier('lat_pulldown'),
      ),
      isFalse,
    );
  });

  test('appearance recommendations respect independent submodules', () {
    final profile = UserProfile(
      preferredName: 'Minimal',
      appearanceModules: const {AppearanceModule.scalp},
    );
    final recommendations = const AppearanceRecommendationGenerator()
        .recommendations(
          score: AppearanceScore(
            beard: 0,
            buzzCut: 0,
            skinRoutineCompletion: 0,
            scalpRoutineCompletion: 0,
            routineCompletion: 0,
            consistency: 0,
            photoCompliance: 100,
            overall: 0,
          ),
          buzzCutSchedule: BuzzCutSchedule(
            recommendedIntervalDays: 14,
            isOverdue: true,
            daysOverdue: 3,
            daysUntilDue: 0,
          ),
          personalization: engine.context(profile),
        );
    expect(
      recommendations.where((item) => item.message.contains('beard')),
      isEmpty,
    );
    expect(
      recommendations.where((item) => item.message.contains('buzz cut')),
      isEmpty,
    );
    expect(
      recommendations.where((item) => item.message.contains('scalp')),
      isNotEmpty,
    );
  });
}
