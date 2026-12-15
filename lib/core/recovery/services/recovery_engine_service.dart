import '../../appearance/appearance.dart';
import '../../database/enums/database_enums.dart';
import '../../database/models/ritual_task_model.dart';
import '../../database/repositories/ritual_task_repository.dart';
import '../../exercise/exercise.dart' as exercise;
import '../../health_engine/health_engine.dart';
import '../../nutrition/nutrition.dart';
import '../../planning/planning.dart';
import '../calculators/recovery_score_calculator.dart';
import '../knowledge/recovery_knowledge.dart';
import '../models/recovery_models.dart';
import '../recommendations/recovery_recommendation_generator.dart';
import '../repositories/recovery_snapshot_repository.dart';
import '../validators/recovery_validator.dart';

final class RecoveryEngineService {
  const RecoveryEngineService({
    required this.planningService,
    required this.healthEngineService,
    required this.nutritionEngineService,
    required this.workoutRepository,
    required this.taskRepository,
    required this.snapshotRepository,
    this.appearanceEngineService,
    this.calculator = const RecoveryScoreCalculator(),
    this.validator = const RecoveryValidator(),
    this.recommendationGenerator = const RecoveryRecommendationGenerator(),
  });

  final PlanningService planningService;
  final HealthEngineService healthEngineService;
  final NutritionEngineService nutritionEngineService;
  final exercise.WorkoutSessionRepository workoutRepository;
  final RitualTaskRepository taskRepository;
  final RecoverySnapshotRepository snapshotRepository;
  final AppearanceEngineService? appearanceEngineService;
  final RecoveryScoreCalculator calculator;
  final RecoveryValidator validator;
  final RecoveryRecommendationGenerator recommendationGenerator;

  Future<RecoverySnapshot> loadTodaySnapshot({DateTime? today}) {
    return generateTodaySnapshot(today: today ?? DateTime.now().toUtc());
  }

  Future<RecoverySnapshot> generateTodaySnapshot({
    DateTime? today,
    String? localDate,
  }) async {
    final date = localDate == null
        ? today ?? DateTime.now().toUtc()
        : _parseLocalDate(localDate);
    final plan = await planningService.ensureTodayPlan(today: date);
    final snapshotDate = localDate ?? plan.planDate;
    return generateSnapshot(localDate: snapshotDate, plan: plan);
  }

  Future<RecoverySnapshot> generateSnapshot({
    required String localDate,
    ExecutionPlan? plan,
  }) async {
    validator.localDate(localDate);
    final executionPlan =
        plan ??
        await planningService.ensureTodayPlan(
          today: _parseLocalDate(localDate),
        );
    final health = await healthEngineService.loadSummary(localDate: localDate);
    final nutrition = await nutritionEngineService.loadSummary(
      localDate: localDate,
    );
    final workouts = await workoutRepository.getSessionsByDate(localDate);
    final tasks = await taskRepository.getByDate(localDate);
    final appearance = await appearanceEngineService?.generateSnapshot(
      localDate: localDate,
    );
    final history = RecoveryHistory(
      snapshots: await _previousSnapshots(localDate),
    );
    final factors = _factors(
      plan: executionPlan,
      health: health,
      nutrition: nutrition,
      workouts: workouts,
      tasks: tasks,
      appearance: appearance,
    );
    final score = calculator.calculate(factors: factors, history: history);
    final readiness = calculator.readiness(score);
    final warnings = recommendationGenerator.warnings(
      score: score,
      readiness: readiness,
    );
    final recommendations = recommendationGenerator.recommendations(
      score: score,
      readiness: readiness,
    );
    final status = calculator.status(score.overall);
    final snapshot = RecoverySnapshot(
      localDate: localDate,
      score: score,
      readiness: readiness,
      status: status,
      category: status,
      factors: factors,
      warnings: warnings,
      recommendations: recommendations,
      nextRecoveryAction: recommendationGenerator.nextAction(
        score: score,
        recommendations: recommendations,
      ),
      trend: calculator.trend(currentScore: score.overall, history: history),
    );
    return persistSnapshot(snapshot);
  }

  Future<RecoverySnapshot> refreshAfterHealthChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<RecoverySnapshot> refreshAfterWorkoutChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<RecoverySnapshot> refreshAfterNutritionChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<RecoverySnapshot> refreshAfterSmokingUpdate({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<RecoverySnapshot> refreshAfterAppearanceChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<RecoverySnapshot> persistSnapshot(RecoverySnapshot snapshot) {
    return snapshotRepository.save(snapshot);
  }

  RecoveryPlanningGuidance planningGuidance(RecoverySnapshot snapshot) {
    return RecoveryPlanningGuidance(
      shouldDowngradeWorkoutIntensity:
          snapshot.readiness.downgradeWorkoutIntensity,
      message: snapshot.readiness.downgradeWorkoutIntensity
          ? 'Recovery recommends downgrading workout intensity without regenerating the plan.'
          : 'Recovery supports the planned workout intensity.',
    );
  }

  Future<List<RecoverySnapshot>> _previousSnapshots(String localDate) {
    final today = _parseLocalDate(localDate);
    final start = _localDate(today.subtract(const Duration(days: 6)));
    final end = _localDate(today.subtract(const Duration(days: 1)));
    return snapshotRepository.getRange(start, end);
  }

  List<RecoveryFactor> _factors({
    required ExecutionPlan plan,
    required HealthSummary health,
    required NutritionSummary nutrition,
    required List<exercise.WorkoutSession> workouts,
    required List<RitualTaskModel> tasks,
    AppearanceSnapshot? appearance,
  }) {
    return <RecoveryFactor>[
      _factor(
        type: RecoveryFactorType.sleep,
        score: _score(health.sleepCompletionPercent * 100),
        actual: health.sleepMinutes.toDouble(),
        target: health.sleepTargetMinutes.toDouble(),
        unit: 'minutes',
        message: 'Sleep supports recovery readiness.',
      ),
      _factor(
        type: RecoveryFactorType.hydration,
        score: _score(health.waterCompletionPercent * 100),
        actual: health.waterMl.toDouble(),
        target: health.waterTargetMl.toDouble(),
        unit: 'ml',
        message: 'Hydration supports today\'s execution capacity.',
      ),
      _factor(
        type: RecoveryFactorType.workoutCompletion,
        score: _workoutCompletion(workouts),
        actual: workouts
            .where(
              (item) => item.status == exercise.WorkoutSessionStatus.completed,
            )
            .length
            .toDouble(),
        target: workouts.isEmpty ? 1 : workouts.length.toDouble(),
        unit: 'sessions',
        message: 'Workout completion is balanced against recovery state.',
      ),
      _factor(
        type: RecoveryFactorType.workoutIntensity,
        score: _workoutIntensity(workouts: workouts, health: health),
        actual: _averageWorkoutDifficulty(workouts),
        target: 3,
        unit: 'level',
        message: 'Intensity should match sleep, hydration, and nutrition.',
      ),
      _factor(
        type: RecoveryFactorType.nutrition,
        score: _score(nutrition.score),
        actual: nutrition.score,
        target: 100,
        unit: 'score',
        message: 'Nutrition provides recovery fuel.',
      ),
      _factor(
        type: RecoveryFactorType.smoking,
        score: _smokingScore(health),
        actual: health.cigaretteCount.toDouble(),
        target: 0,
        unit: 'cigarettes',
        message: 'Lower smoking improves recovery capacity.',
      ),
      _factor(
        type: RecoveryFactorType.currentStreak,
        score: _score((plan.journeyState.daysCompleted.clamp(0, 7) / 7) * 100),
        actual: plan.journeyState.daysCompleted.toDouble(),
        target: 7,
        unit: 'days',
        message: 'Current streak reflects recent recovery discipline.',
      ),
      _factor(
        type: RecoveryFactorType.discipline,
        score: _taskCompletion(tasks),
        actual: tasks
            .where((task) => task.status == TaskStatus.completed)
            .length
            .toDouble(),
        target: tasks.isEmpty ? 1 : tasks.length.toDouble(),
        unit: 'tasks',
        message: 'Execution discipline protects recovery.',
      ),
      _factor(
        type: RecoveryFactorType.recoveryRoutine,
        score: _recoveryRoutineCompletion(tasks),
        actual: _recoveryTasks(tasks)
            .where((task) => task.status == TaskStatus.completed)
            .length
            .toDouble(),
        target: _recoveryTasks(tasks).isEmpty
            ? 1
            : _recoveryTasks(tasks).length.toDouble(),
        unit: 'tasks',
        message:
            'Recovery routines include rest, hydration, mobility, and care.',
      ),
      _factor(
        type: RecoveryFactorType.appearance,
        score: _score(appearance?.score.overall ?? 0),
        actual: appearance?.score.overall ?? 0,
        target: 100,
        unit: 'score',
        message: 'Appearance recovery routines contribute to readiness.',
      ),
    ];
  }

  RecoveryFactor _factor({
    required RecoveryFactorType type,
    required double score,
    required double actual,
    required double target,
    required String unit,
    required String message,
  }) {
    final definition = RecoveryKnowledgeBase.targetFor(type);
    return RecoveryFactor(
      type: type,
      label: definition.label,
      score: _score(score),
      weight: definition.weight,
      target: target,
      actual: actual,
      unit: unit,
      message: message,
    );
  }

  double _workoutCompletion(List<exercise.WorkoutSession> workouts) {
    if (workouts.isEmpty) {
      return 50;
    }
    final scores = workouts.map((session) {
      final summary = session.summary;
      final completion = summary.totalExercises <= 0
          ? 0.0
          : (summary.completedExercises / summary.totalExercises) * 100;
      return switch (session.status) {
        exercise.WorkoutSessionStatus.completed =>
          completion <= 0 ? 100.0 : completion,
        exercise.WorkoutSessionStatus.active =>
          completion <= 0 ? 50.0 : completion,
        exercise.WorkoutSessionStatus.planned => 35.0,
        exercise.WorkoutSessionStatus.skipped => 10.0,
      };
    });
    return _score(
      scores.fold<double>(0, (sum, item) => sum + item) / workouts.length,
    );
  }

  double _workoutIntensity({
    required List<exercise.WorkoutSession> workouts,
    required HealthSummary health,
  }) {
    if (workouts.isEmpty) {
      return 75;
    }
    final difficulty = _averageWorkoutDifficulty(workouts);
    final bodySupport = _score(
      ((health.sleepCompletionPercent * 100) * 0.45) +
          ((health.waterCompletionPercent * 100) * 0.35) +
          ((health.nutritionCompletionPercent * 100) * 0.20),
    );
    if (difficulty >= 3 && bodySupport < 55) {
      return _score(bodySupport * 0.70);
    }
    if (difficulty >= 2 && bodySupport < 45) {
      return _score(bodySupport * 0.85);
    }
    return _score(70 + (bodySupport * 0.30));
  }

  double _averageWorkoutDifficulty(List<exercise.WorkoutSession> workouts) {
    if (workouts.isEmpty) {
      return 0;
    }
    return workouts.fold<double>(
          0,
          (sum, item) => sum + item.plan.difficultyLevel,
        ) /
        workouts.length;
  }

  double _smokingScore(HealthSummary health) {
    if (!health.smokingTracked) {
      return 55;
    }
    return switch (health.smokingReductionSignal) {
      SmokingReductionSignal.lower => 100,
      SmokingReductionSignal.same => health.cigaretteCount == 0 ? 100 : 75,
      SmokingReductionSignal.higher => 25,
      SmokingReductionSignal.noPreviousData =>
        health.cigaretteCount == 0 ? 100 : 65,
    };
  }

  double _taskCompletion(List<RitualTaskModel> tasks) {
    if (tasks.isEmpty) {
      return 50;
    }
    final completed = tasks
        .where((task) => task.status == TaskStatus.completed)
        .length;
    return _score((completed / tasks.length) * 100);
  }

  double _recoveryRoutineCompletion(List<RitualTaskModel> tasks) {
    final recoveryTasks = _recoveryTasks(tasks);
    if (recoveryTasks.isEmpty) {
      return 60;
    }
    final completed = recoveryTasks
        .where((task) => task.status == TaskStatus.completed)
        .length;
    return _score((completed / recoveryTasks.length) * 100);
  }

  List<RitualTaskModel> _recoveryTasks(List<RitualTaskModel> tasks) {
    return tasks
        .where((task) {
          final title = '${task.title} ${task.description ?? ''}'.toLowerCase();
          final categoryMatch =
              task.category == TaskCategory.sleep ||
              task.category == TaskCategory.water ||
              task.category == TaskCategory.scalp ||
              task.category == TaskCategory.grooming;
          return categoryMatch ||
              RecoveryKnowledgeBase.recoveryRoutineNeedles.any(title.contains);
        })
        .toList(growable: false);
  }

  double _score(double value) => value.clamp(0, 100).toDouble();
}

DateTime _parseLocalDate(String value) {
  final parts = value.split('-').map(int.parse).toList(growable: false);
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

String _localDate(DateTime value) {
  final utc = DateTime.utc(value.year, value.month, value.day);
  return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
}
