import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/dependency_providers.dart';
import '../../database/enums/database_enums.dart';
import '../../database/repositories/nutrition_log_repository.dart';
import '../../exercise/providers/exercise_providers.dart';
import '../../health_engine/providers/health_engine_providers.dart';
import '../knowledge/food_knowledge_base.dart';
import '../models/nutrition_models.dart';
import '../repositories/nutrition_engine_repository.dart';
import '../services/nutrition_engine_service.dart';
import '../templates/meal_templates.dart';

typedef NutritionEngineClock = DateTime Function();

final nutritionEngineClockProvider = Provider<NutritionEngineClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final nutritionLogRepositoryProvider = Provider<NutritionLogRepository>(
  (ref) => NutritionLogRepository(ref.watch(appDatabaseProvider)),
);

final nutritionEngineRepositoryProvider = Provider<NutritionEngineRepository>(
  (ref) => NutritionEngineRepository(ref.watch(nutritionLogRepositoryProvider)),
);

final nutritionEngineProvider = Provider<NutritionEngineService>((ref) {
  return NutritionEngineService(
    settingsRepository: ref.watch(appSettingsRepositoryProvider),
    nutritionRepository: ref.watch(nutritionEngineRepositoryProvider),
    taskRepository: ref.watch(ritualTaskRepositoryProvider),
    planningService: ref.watch(planningProvider),
    workoutRepository: ref.watch(workoutSessionRepositoryProvider),
    clock: ref.watch(nutritionEngineClockProvider),
    profileRepository: ref.watch(userProfileRepositoryProvider),
    personalization: ref.watch(personalizationEngineProvider),
  );
});

final nutritionSummaryProvider = FutureProvider<NutritionSummary>((ref) {
  final now = ref.watch(nutritionEngineClockProvider)();
  return ref.watch(nutritionEngineProvider).loadTodayNutrition(today: now);
});

final nutritionMealTemplateProvider = FutureProvider<MealTemplate>((ref) {
  final now = ref.watch(nutritionEngineClockProvider)();
  return ref.watch(nutritionEngineProvider).todayMealTemplate(today: now);
});

final nutritionQuickFoodsProvider = Provider<List<FoodDefinition>>(
  (ref) => NutritionFoodKnowledgeBase.quickLogFoods,
);

final nutritionMealTemplatesProvider = Provider<List<MealTemplate>>(
  (ref) => NutritionMealTemplates.all,
);

final nutritionQuickLogControllerProvider =
    Provider<NutritionQuickLogController>(
      (ref) => NutritionQuickLogController(ref),
    );

final class NutritionQuickLogController {
  const NutritionQuickLogController(this.ref);

  final Ref ref;

  Future<void> quickAdd({
    required String foodName,
    MealType mealType = MealType.snack,
    double quantity = 1,
  }) async {
    final now = ref.read(nutritionEngineClockProvider)();
    final localDate =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    await ref
        .read(nutritionEngineProvider)
        .quickLogFood(
          localDate: localDate,
          mealType: mealType,
          foodName: foodName,
          quantity: quantity,
        );
    ref.invalidate(nutritionSummaryProvider);
    ref.invalidate(nutritionMealTemplateProvider);
    ref.invalidate(healthSummaryProvider);
    ref.read(healthChangeTokenProvider.notifier).state++;
  }
}
