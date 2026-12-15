import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/models/ritual_task_model.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/nutrition_log_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/exercise/exercise.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/knowledge/repositories/knowledge_repository.dart';
import 'package:d365_ritual_os/core/nutrition/nutrition.dart';
import 'package:d365_ritual_os/core/planning/planning.dart';
import 'package:d365_ritual_os/core/profile/models/profile_models.dart';
import 'package:d365_ritual_os/core/profile/repositories/user_profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late Database db;
  late AppSettingsRepository settingsRepository;
  late RitualTaskRepository taskRepository;
  late NutritionEngineRepository nutritionRepository;
  late WorkoutSessionRepository workoutRepository;
  late PlanningService planningService;
  late NutritionEngineService nutritionService;
  late HealthEngineService healthService;
  late DisciplineEngineService disciplineService;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    db = database.requireOpenDatabase();
    settingsRepository = AppSettingsRepository(db);
    taskRepository = RitualTaskRepository(db);
    nutritionRepository = NutritionEngineRepository(NutritionLogRepository(db));
    workoutRepository = WorkoutSessionRepository(db);
    planningService = _createPlanningService(
      db: db,
      settingsRepository: settingsRepository,
      taskRepository: taskRepository,
    );
    nutritionService = NutritionEngineService(
      settingsRepository: settingsRepository,
      nutritionRepository: nutritionRepository,
      taskRepository: taskRepository,
      planningService: planningService,
      workoutRepository: workoutRepository,
      profileRepository: UserProfileRepository(db),
    );
    healthService = _createHealthService(
      db: db,
      taskRepository: taskRepository,
      nutritionLogRepository: NutritionLogRepository(db),
    );
    disciplineService = DisciplineEngineService(
      planningService: planningService,
      healthEngineService: healthService,
      taskRepository: taskRepository,
      snapshotRepository: DisciplineSnapshotRepository(db),
    );
    await settingsRepository.setValue(
      'journey_start_date',
      '2026-07-01',
      valueType: 'date',
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('vegetarian meal template excludes meat, fish, and eggs', () async {
    await UserProfileRepository(db).create(
      UserProfile(
        preferredName: 'Vegetarian',
        primaryGoal: PrimaryGoal.generalHealth,
        journeyStartDate: '2026-07-01',
        nutritionPreference: NutritionPreference.vegetarian,
      ),
    );
    final template = await nutritionService.todayMealTemplate(
      today: DateTime.utc(2026, 7, 1),
    );
    final foods = template.meals.expand((meal) => meal.foods);
    expect(
      foods,
      isNot(
        contains(
          isA<FoodDefinition>().having(
            (food) => food.identifier,
            'identifier',
            anyOf(
              'chicken',
              'chicken_curry',
              'fish',
              'andhra_fish_curry',
              'mutton',
              'eggs',
            ),
          ),
        ),
      ),
    );
  });

  test(
    'food knowledge base contains required foods and blocks banned curd terms',
    () {
      final names = NutritionFoodKnowledgeBase.foods
          .map((food) => food.name)
          .toSet();
      const quickFoods = <String>{
        'Eggs',
        'Chicken',
        'Fish',
        'Mutton',
        'Rice',
        'Brown Rice',
        'Dal',
        'Sambar',
        'Roti',
        'Chapati',
        'Idli',
        'Dosa',
        'Upma',
        'Poha',
        'Oats',
        'Milk',
        'Paneer',
        'Peanuts',
        'Almonds',
        'Banana',
        'Apple',
        'Orange',
        'Vegetable Curry',
        'Chicken Curry',
        'Leafy Greens',
        'Protein Shake',
        'Boiled Vegetables',
        'Sprouts',
      };

      expect(names, containsAll(quickFoods));
      expect(
        NutritionFoodKnowledgeBase.foods.map((food) => food.category),
        containsAll(FoodCategory.values),
      );
      expect(NutritionFoodPolicy.isAllowedFoodName('Curd'), isFalse);
      expect(NutritionFoodPolicy.isAllowedFoodName('Yogurt'), isFalse);
      expect(NutritionFoodPolicy.isAllowedFoodName('Yoghurt'), isFalse);
      expect(
        NutritionFoodKnowledgeBase.foods.every(
          (food) => NutritionFoodPolicy.isAllowedFoodName(food.name),
        ),
        isTrue,
      );
      expect(
        NutritionFoodPolicy.safeAlternativesFor('curd'),
        isNot(contains(anyOf('Curd', 'Yogurt', 'Yoghurt'))),
      );
    },
  );

  test('meal templates cover milestone profiles and avoid banned foods', () {
    final titles = NutritionMealTemplates.all
        .map((template) => template.title)
        .toSet();
    final allTemplateFoods = NutritionMealTemplates.all
        .expand((template) => template.meals)
        .expand((meal) => meal.foods)
        .map((food) => food.name)
        .toList(growable: false);

    expect(
      titles,
      containsAll(<String>{
        'Fat Loss',
        'Muscle Gain',
        'Maintenance',
        'Recovery',
        'Office Day',
        'Travel Day',
        'Weekend',
        'Rest Day',
        'High Activity Day',
      }),
    );
    expect(
      allTemplateFoods.every(NutritionFoodPolicy.isAllowedFoodName),
      isTrue,
    );
  });

  test(
    'quick logging persists macros, supports quantity, and rejects invalid input',
    () async {
      await settingsRepository.setValue('nutrition_target_calories', '500');
      await settingsRepository.setValue('nutrition_target_protein_g', '30');
      await settingsRepository.setValue('nutrition_target_carbs_g', '80');
      await settingsRepository.setValue('nutrition_target_fat_g', '25');
      await settingsRepository.setValue('nutrition_target_meals', '3');

      final log = await nutritionService.quickLogFood(
        localDate: '2026-07-06',
        mealType: MealType.breakfast,
        foodName: 'Eggs',
        quantity: 2,
      );
      final summary = await nutritionService.loadSummary(
        localDate: '2026-07-06',
      );

      expect(log.id, isNotNull);
      expect(log.foodName, 'Eggs');
      expect(log.proteinG, greaterThan(10));
      expect(summary.mealCount, 1);
      expect(summary.macros.calories, greaterThan(100));
      expect(summary.proteinCompletionPercent, greaterThan(0));
      expect(summary.calorieCompletionPercent, greaterThan(0));
      expect(summary.score, inInclusiveRange(1, 100));
      await expectLater(
        nutritionService.quickLogFood(
          localDate: '2026-07-06',
          mealType: MealType.breakfast,
          foodName: 'Eggs',
          quantity: 2,
        ),
        throwsArgumentError,
      );
      await expectLater(
        nutritionService.quickLogFood(
          localDate: '2026-07-06',
          mealType: MealType.snack,
          foodName: 'Banana',
          quantity: -1,
        ),
        throwsArgumentError,
      );
    },
  );

  test(
    'manual meal logging rejects impossible macros and banned foods',
    () async {
      await expectLater(
        nutritionService.saveMealLog(
          MealLog(
            localDate: '2026-07-06',
            mealType: MealType.lunch,
            foodName: 'Curd',
            quantity: 1,
            quantityUnit: 'bowl',
            macros: const MacroSummary(
              calories: 120,
              proteinG: 5,
              carbsG: 8,
              fatG: 6,
            ),
          ),
        ),
        throwsArgumentError,
      );
      await expectLater(
        nutritionService.saveMealLog(
          MealLog(
            localDate: '2026-07-06',
            mealType: MealType.lunch,
            foodName: 'Impossible Food',
            quantity: 1,
            quantityUnit: 'plate',
            macros: const MacroSummary(
              calories: 80,
              proteinG: 100,
              carbsG: 100,
              fatG: 100,
            ),
          ),
        ),
        throwsArgumentError,
      );
    },
  );

  test(
    'planning and exercise context change meal template and protein target',
    () async {
      await settingsRepository.setValue(
        'journey_start_date',
        '2026-04-07',
        valueType: 'date',
      );
      final beforeWorkout = await nutritionService.todayMealTemplate(
        today: DateTime.utc(2026, 7, 6, 9),
      );
      final session = await workoutRepository.createSession(
        WorkoutSession(
          plan: WorkoutPlanTemplates.byIdentifier('muscle_gain'),
          scheduledDate: '2026-07-06',
          status: WorkoutSessionStatus.completed,
          records: const <ExerciseRecord>[],
          summary: const WorkoutSummary(
            durationMinutes: 45,
            estimatedCalories: 260,
            estimatedSteps: 3000,
            estimatedDistanceKm: 2.1,
            totalExercises: 5,
            completedExercises: 5,
          ),
          finishedAt: DateTime.utc(2026, 7, 6, 8).toIso8601String(),
        ),
      );
      final summary = await nutritionService.loadSummary(
        localDate: session.scheduledDate,
      );

      expect(beforeWorkout.title, anyOf('Fat Loss', 'Muscle Gain'));
      expect(summary.target.proteinG, greaterThan(120));
      expect(
        summary.recommendations.map((item) => item.title),
        contains('Post-workout protein'),
      );
    },
  );

  test(
    'nutrition contributes to HealthSummary and DisciplineSnapshot',
    () async {
      await taskRepository.create(
        RitualTaskModel.create(
          taskDate: '2026-07-06',
          category: TaskCategory.nutrition,
          title: 'Protein Goal',
          targetValue: 100,
          targetUnit: 'score',
        ),
      );
      await nutritionService.quickLogFood(
        localDate: '2026-07-06',
        mealType: MealType.breakfast,
        foodName: 'Protein Shake',
        quantity: 1,
      );
      await nutritionService.quickLogFood(
        localDate: '2026-07-06',
        mealType: MealType.snack,
        foodName: 'Sprouts',
        quantity: 1,
      );

      final health = await healthService.loadSummary(localDate: '2026-07-06');
      final discipline = await disciplineService.loadTodaySnapshot(
        today: DateTime.utc(2026, 7, 6, 10),
      );

      expect(health.nutritionCalories, greaterThan(0));
      expect(health.nutritionProteinG, greaterThan(0));
      expect(health.nutritionCompletionPercent, greaterThan(0));
      expect(discipline.nutritionScore, greaterThan(0));
    },
  );

  test('recommendations and warnings explain mission support gaps', () async {
    await settingsRepository.setValue('nutrition_target_protein_g', '120');
    await settingsRepository.setValue('nutrition_target_calories', '2200');

    final empty = await nutritionService.loadSummary(localDate: '2026-07-06');
    await nutritionService.quickLogFood(
      localDate: '2026-07-06',
      mealType: MealType.tea,
      foodName: 'Milk',
      quantity: 1,
    );
    final partial = await nutritionService.loadSummary(localDate: '2026-07-06');

    expect(
      empty.warnings.map((item) => item.title),
      contains('No meals logged'),
    );
    expect(
      partial.recommendations.map((item) => item.message).join(' '),
      contains('protein'),
    );
    expect(partial.hydrationRecommendation.message, contains('water'));
  });
}

PlanningService _createPlanningService({
  required Database db,
  required AppSettingsRepository settingsRepository,
  required RitualTaskRepository taskRepository,
}) {
  final knowledgeRepository = DefaultKnowledgeRepository();
  final coordinator = DailyPlanningCoordinator(
    journeyStateService: JourneyStateService(
      settingsRepository: settingsRepository,
      knowledgeRepository: knowledgeRepository,
    ),
    phaseEngine: PhaseEngine(knowledgeRepository: knowledgeRepository),
    missionGenerator: MissionGenerator(
      knowledgeRepository: knowledgeRepository,
    ),
    routineGenerator: RoutineGenerator(
      knowledgeRepository: knowledgeRepository,
    ),
    taskGenerator: TaskGenerator(
      knowledgeRepository: knowledgeRepository,
      taskRepository: taskRepository,
    ),
    ruleEngine: PlanningRuleEngine(knowledgeRepository: knowledgeRepository),
    executionPlanService: ExecutionPlanService(
      knowledgeRepository: knowledgeRepository,
      missionRepository: MissionInstanceRepository(db),
      routineRepository: RoutineInstanceRepository(db),
      executionPlanRepository: ExecutionPlanRepository(db),
    ),
  );
  return PlanningService(coordinator: coordinator);
}

HealthEngineService _createHealthService({
  required Database db,
  required RitualTaskRepository taskRepository,
  required NutritionLogRepository nutritionLogRepository,
}) {
  return HealthEngineService(
    settingsRepository: AppSettingsRepository(db),
    waterRepository: WaterLogRepository(db),
    sleepRepository: SleepLogRepository(db),
    stepRepository: StepLogRepository(db),
    smokingRepository: SmokingLogRepository(db),
    measurementRepository: BodyMeasurementRepository(db),
    healthReadingRepository: HealthReadingRepository(db),
    taskRepository: taskRepository,
    nutritionLogRepository: nutritionLogRepository,
  );
}
