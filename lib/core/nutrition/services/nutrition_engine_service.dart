import '../../database/enums/database_enums.dart';
import '../../database/models/model_helpers.dart';
import '../../database/repositories/app_settings_repository.dart';
import '../../database/repositories/ritual_task_repository.dart';
import '../../exercise/models/exercise_models.dart';
import '../../exercise/repositories/workout_session_repository.dart';
import '../../planning/planning.dart';
import '../calculators/nutrition_score_calculator.dart';
import '../knowledge/food_knowledge_base.dart';
import '../models/nutrition_models.dart';
import '../recommendations/nutrition_recommendation_generator.dart';
import '../repositories/nutrition_engine_repository.dart';
import '../templates/meal_templates.dart';
import '../validators/nutrition_validator.dart';
import '../../profile/models/profile_models.dart';
import '../../profile/repositories/user_profile_repository.dart';
import '../../profile/personalization/personalization_engine_service.dart';

typedef NutritionClock = DateTime Function();

final class NutritionEngineService {
  const NutritionEngineService({
    required this.settingsRepository,
    required this.nutritionRepository,
    required this.taskRepository,
    required this.planningService,
    required this.workoutRepository,
    this.calculator = const NutritionScoreCalculator(),
    this.validator = const NutritionValidator(),
    this.recommendationGenerator = const NutritionRecommendationGenerator(),
    this.clock = DateTime.now,
    this.profileRepository,
    this.personalization = const PersonalizationEngineService(),
  });

  final AppSettingsRepository settingsRepository;
  final NutritionEngineRepository nutritionRepository;
  final RitualTaskRepository taskRepository;
  final PlanningService planningService;
  final WorkoutSessionRepository workoutRepository;
  final NutritionScoreCalculator calculator;
  final NutritionValidator validator;
  final NutritionRecommendationGenerator recommendationGenerator;
  final NutritionClock clock;
  final UserProfileRepository? profileRepository;
  final PersonalizationEngineService personalization;

  Future<NutritionSummary> loadTodayNutrition({DateTime? today}) {
    return loadSummary(localDate: _localDate(today ?? clock().toUtc()));
  }

  Future<NutritionSummary> loadSummary({required String localDate}) async {
    final logs = await nutritionRepository.getLogsForDate(localDate);
    final macros = logs.fold<MacroSummary>(
      MacroSummary.zero,
      (sum, log) => sum + log.macros,
    );
    final completedWorkout = await _hasCompletedWorkout(localDate);
    final target = await _targetForDate(
      localDate: localDate,
      completedWorkout: completedWorkout,
    );
    final mealTypes = logs.map((log) => log.mealType).toSet();
    final template = await _templateForLocalDate(
      localDate,
      completedWorkout: completedWorkout,
    );
    final score = calculator.score(
      macros: macros,
      target: target,
      mealCount: mealTypes.length,
    );
    return NutritionSummary(
      localDate: localDate,
      logs: List<MealLog>.unmodifiable(logs),
      macros: macros,
      target: target,
      mealCount: mealTypes.length,
      score: score,
      proteinCompletionPercent: calculator.completion(
        macros.proteinG,
        target.proteinG,
      ),
      calorieCompletionPercent: calculator.completion(
        macros.calories,
        target.calories,
      ),
      hydrationRecommendation: recommendationGenerator.hydration(
        macros: macros,
        target: target,
      ),
      recommendations: recommendationGenerator.recommendations(
        macros: macros,
        target: target,
        completedWorkout: completedWorkout,
        template: template,
      ),
      warnings: recommendationGenerator.warnings(
        macros: macros,
        target: target,
        mealCount: mealTypes.length,
      ),
      template: template,
    );
  }

  Future<MealTemplate> todayMealTemplate({DateTime? today}) {
    final now = today ?? clock().toUtc();
    return _templateForLocalDate(_localDate(now), today: now);
  }

  Future<MealLog> quickLogFood({
    required String localDate,
    required MealType mealType,
    required String foodName,
    required double quantity,
    String? notes,
  }) async {
    validator.foodName(foodName);
    validator.quantity(quantity);
    final profile = await profileRepository?.getActive();
    if (profile != null &&
        !profile.healthModules.contains(HealthModule.nutrition)) {
      throw StateError('Nutrition is disabled for this profile.');
    }
    if (profile != null &&
        PersonalizationContext(profile: profile).excludesFood(foodName)) {
      throw ArgumentError(
        'Food conflicts with a configured profile exclusion.',
      );
    }
    final food = NutritionFoodKnowledgeBase.byName(foodName);
    return saveMealLog(
      MealLog(
        localDate: localDate,
        mealType: mealType,
        foodName: food.name,
        quantity: quantity,
        quantityUnit: food.servingUnit,
        macros: food.macrosForQuantity(quantity),
        notes: notes,
      ),
    );
  }

  Future<MealLog> saveMealLog(MealLog log) async {
    validator.mealLog(log);
    await _rejectImmediateDuplicate(log);
    final now = utcNowIso();
    final created = await nutritionRepository.createLog(
      log.copyWith(createdAt: log.createdAt ?? now, updatedAt: now),
    );
    await _updateNutritionTasks(localDate: created.localDate);
    return created;
  }

  Future<NutritionTarget> targetForDate({required String localDate}) async {
    return _targetForDate(
      localDate: localDate,
      completedWorkout: await _hasCompletedWorkout(localDate),
    );
  }

  Future<void> _rejectImmediateDuplicate(MealLog log) async {
    final existing = await nutritionRepository.getLogsForDate(log.localDate);
    final now = DateTime.parse(log.createdAt ?? utcNowIso()).toUtc();
    for (final item in existing) {
      final sameEntry =
          item.mealType == log.mealType &&
          item.foodName.toLowerCase() == log.foodName.toLowerCase() &&
          item.quantity == log.quantity;
      if (!sameEntry) {
        continue;
      }
      final createdAt = item.createdAt == null
          ? now
          : DateTime.parse(item.createdAt!).toUtc();
      if (now.difference(createdAt).abs() <= const Duration(minutes: 2)) {
        throw ArgumentError('Duplicate immediate nutrition entry');
      }
    }
  }

  Future<NutritionTarget> _targetForDate({
    required String localDate,
    required bool completedWorkout,
  }) async {
    final base = NutritionTarget(
      calories: await _doubleSetting('nutrition_target_calories', 2200),
      proteinG: await _doubleSetting('nutrition_target_protein_g', 120),
      carbsG: await _doubleSetting('nutrition_target_carbs_g', 230),
      fatG: await _doubleSetting('nutrition_target_fat_g', 70),
      meals: await _intSetting('nutrition_target_meals', 4),
      waterMl: await _intSetting('nutrition_target_water_ml', 3000),
    );
    if (!completedWorkout) {
      return base;
    }
    return NutritionTarget(
      calories: base.calories + 150,
      proteinG: base.proteinG + 20,
      carbsG: base.carbsG + 25,
      fatG: base.fatG,
      meals: base.meals,
      waterMl: base.waterMl + 300,
    );
  }

  Future<MealTemplate> _templateForLocalDate(
    String localDate, {
    DateTime? today,
    bool? completedWorkout,
  }) async {
    final now = today ?? _parseLocalDate(localDate);
    final plan = await planningService.ensureTodayPlan(today: now);
    final workoutComplete =
        completedWorkout ?? await _hasCompletedWorkout(plan.planDate);
    if (workoutComplete) {
      return _personalize(
        NutritionMealTemplates.byIdentifier('high_activity_day'),
      );
    }
    final phase = plan.phase.title.toLowerCase();
    final missionText =
        '${plan.mission.title} ${plan.mission.focusArea} ${plan.mission.description}'
            .toLowerCase();
    if (plan.warnings.any(
          (warning) => warning.toLowerCase().contains('sleep'),
        ) ||
        missionText.contains('recovery')) {
      return _personalize(NutritionMealTemplates.byIdentifier('recovery'));
    }
    if (phase.contains('fat loss')) {
      return _personalize(NutritionMealTemplates.byIdentifier('fat_loss'));
    }
    if (phase.contains('strength') || missionText.contains('fitness')) {
      return _personalize(NutritionMealTemplates.byIdentifier('muscle_gain'));
    }
    if (missionText.contains('office')) {
      return _personalize(NutritionMealTemplates.byIdentifier('office_day'));
    }
    return _personalize(NutritionMealTemplates.byIdentifier('maintenance'));
  }

  Future<MealTemplate> _personalize(MealTemplate template) async {
    final profile = await profileRepository?.getActive();
    if (profile == null) return template;
    final meals = template.meals
        .map((meal) {
          final permitted = meal.foods
              .where((food) => personalization.allowsFood(profile, food))
              .toList(growable: false);
          if (permitted.isNotEmpty) {
            return MealDefinition(
              title: meal.title,
              mealType: meal.mealType,
              foods: permitted,
              description: meal.description,
            );
          }
          final fallback = _fallbackFood(profile);
          return MealDefinition(
            title: meal.title,
            mealType: meal.mealType,
            foods: <FoodDefinition>[fallback],
            description: meal.description,
          );
        })
        .toList(growable: false);
    return MealTemplate(
      identifier: template.identifier,
      title: template.title,
      description: template.description,
      meals: meals,
      recommendedFor: template.recommendedFor,
      target: template.target,
    );
  }

  FoodDefinition _fallbackFood(UserProfile profile) {
    for (final name in const <String>[
      'Boiled Vegetables',
      'Dal',
      'Rice',
      'Oats',
      'Sprouts',
    ]) {
      final food = NutritionFoodKnowledgeBase.byName(name);
      if (personalization.allowsFood(profile, food)) return food;
    }
    return NutritionFoodKnowledgeBase.byName('Rice');
  }

  Future<bool> _hasCompletedWorkout(String localDate) async {
    final sessions = await workoutRepository.getSessionsByDate(localDate);
    return sessions.any(
      (session) => session.status == WorkoutSessionStatus.completed,
    );
  }

  Future<void> _updateNutritionTasks({required String localDate}) async {
    final summary = await loadSummary(localDate: localDate);
    final tasks = await taskRepository.getByDate(localDate);
    for (final task in tasks) {
      final title = task.title.toLowerCase();
      final isNutrition =
          task.category == TaskCategory.nutrition ||
          title.contains('protein') ||
          title.contains('nutrition') ||
          title.contains('meal');
      if (!isNutrition) {
        continue;
      }
      await taskRepository.update(
        task.copyWith(
          status: summary.score >= 70 ? TaskStatus.completed : task.status,
          completedAt: summary.score >= 70
              ? task.completedAt ?? utcNowIso()
              : task.completedAt,
          actualValue: summary.score,
          actualUnit: 'score',
          updatedAt: utcNowIso(),
        ),
      );
    }
  }

  Future<double> _doubleSetting(String key, double fallback) async {
    return double.tryParse(await settingsRepository.getValue(key) ?? '') ??
        fallback;
  }

  Future<int> _intSetting(String key, int fallback) async {
    return int.tryParse(await settingsRepository.getValue(key) ?? '') ??
        fallback;
  }

  DateTime _parseLocalDate(String value) {
    final parts = value.split('-').map(int.parse).toList(growable: false);
    return DateTime.utc(parts[0], parts[1], parts[2]);
  }

  String _localDate(DateTime value) {
    final utc = DateTime.utc(value.year, value.month, value.day);
    return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
  }
}
