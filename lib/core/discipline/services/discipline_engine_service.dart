import 'dart:math' as math;

import '../../database/enums/database_enums.dart';
import '../../database/models/ritual_task_model.dart';
import '../../database/repositories/ritual_task_repository.dart';
import '../../health_engine/health_engine.dart';
import '../../planning/planning.dart';
import '../../recovery/recovery.dart';
import '../calculators/discipline_score_calculator.dart';
import '../models/discipline_snapshot.dart';
import '../repositories/discipline_snapshot_repository.dart';

final class DisciplineEngineService {
  const DisciplineEngineService({
    required this.planningService,
    required this.healthEngineService,
    required this.taskRepository,
    required this.snapshotRepository,
    this.recoveryEngineService,
    this.scoreCalculator = const DisciplineScoreCalculator(),
    this.consistencyCalculator = const DisciplineConsistencyCalculator(),
    this.weights = DisciplineScoreWeights.defaults,
  });

  final PlanningService planningService;
  final HealthEngineService healthEngineService;
  final RitualTaskRepository taskRepository;
  final DisciplineSnapshotRepository snapshotRepository;
  final RecoveryEngineService? recoveryEngineService;
  final DisciplineScoreCalculator scoreCalculator;
  final DisciplineConsistencyCalculator consistencyCalculator;
  final DisciplineScoreWeights weights;

  Future<DisciplineSnapshot> loadTodaySnapshot({DateTime? today}) async {
    final now = today ?? DateTime.now().toUtc();
    final plan = await planningService.ensureTodayPlan(today: now);
    return loadSnapshotForPlan(plan: plan);
  }

  Future<DisciplineSnapshot> loadSnapshotForPlan({
    required ExecutionPlan plan,
  }) async {
    final localDate = plan.planDate;
    final health = await healthEngineService.loadSummary(localDate: localDate);
    final tasks = await taskRepository.getByDate(localDate);
    final recovery = await recoveryEngineService?.generateSnapshot(
      localDate: localDate,
      plan: plan,
    );
    final previous = await _previousSnapshots(localDate);
    final snapshot = await generateSnapshot(
      plan: plan,
      healthSummary: health,
      tasks: tasks,
      previousSnapshots: previous,
      recoveryScore: recovery?.score.overall,
    );
    return snapshotRepository.save(snapshot);
  }

  Future<DisciplineSnapshot> generateSnapshot({
    required ExecutionPlan plan,
    required HealthSummary healthSummary,
    required List<RitualTaskModel> tasks,
    required List<DisciplineSnapshot> previousSnapshots,
    double? recoveryScore,
  }) async {
    final movementScore = scoreCalculator.completionScore(
      healthSummary.stepsCompletionPercent,
    );
    final hydrationScore = scoreCalculator.completionScore(
      healthSummary.waterCompletionPercent,
    );
    final sleepScore = scoreCalculator.completionScore(
      healthSummary.sleepCompletionPercent,
    );
    final smokingScore = scoreCalculator.smokingScore(healthSummary);
    final nutritionTaskScore = scoreCalculator.taskCompletionScore(
      tasks,
      categories: const <TaskCategory>{TaskCategory.nutrition},
    );
    final nutritionScore = math.max(
      nutritionTaskScore,
      scoreCalculator.completionScore(healthSummary.nutritionCompletionPercent),
    );
    final appearanceScore = scoreCalculator.taskCompletionScore(
      tasks,
      categories: const <TaskCategory>{
        TaskCategory.grooming,
        TaskCategory.scalp,
        TaskCategory.photo,
        TaskCategory.measurement,
      },
    );
    final completionScore = scoreCalculator.taskCompletionScore(tasks);
    final routineScore = completionScore;
    final missionScore = scoreCalculator.missionScore(tasks);
    final warnings = _warnings(healthSummary);
    final recommendations = _recommendations(healthSummary);
    final nextPriority = _nextPriority(healthSummary, tasks);

    final base = DisciplineSnapshot(
      date: plan.planDate,
      overallScore: 0,
      movementScore: movementScore,
      hydrationScore: hydrationScore,
      sleepScore: sleepScore,
      nutritionScore: nutritionScore,
      recoveryScore: recoveryScore ?? 0,
      appearanceScore: appearanceScore,
      smokingScore: smokingScore,
      routineScore: routineScore,
      missionScore: missionScore,
      completionScore: completionScore,
      consistencyScore: 0,
      warnings: warnings,
      recommendations: recommendations,
      nextPriority: nextPriority,
      todaySuccess: false,
      sevenDaySuccessRate: 0,
      thirtyDaySuccessRate: 0,
      currentStreak: 0,
      longestStreak: 0,
    );
    final preliminaryOverall = weights.weightedOverall(base);
    final preliminaryConsistency = consistencyCalculator.calculate(
      localDate: plan.planDate,
      todayOverallScore: preliminaryOverall,
      previousSnapshots: previousSnapshots,
    );
    final withConsistency = base.copyWith(
      consistencyScore: preliminaryConsistency.score,
    );
    final overall = weights.weightedOverall(withConsistency);
    final consistency = consistencyCalculator.calculate(
      localDate: plan.planDate,
      todayOverallScore: overall,
      previousSnapshots: previousSnapshots,
    );
    return withConsistency.copyWith(
      overallScore: overall,
      consistencyScore: consistency.score,
      todaySuccess: consistency.todaySuccess,
      sevenDaySuccessRate: consistency.sevenDaySuccessRate,
      thirtyDaySuccessRate: consistency.thirtyDaySuccessRate,
      currentStreak: consistency.currentStreak,
      longestStreak: consistency.longestStreak,
    );
  }

  Future<DisciplineConsistency> calculateConsistency({
    required String localDate,
    required double todayOverallScore,
  }) async {
    return consistencyCalculator.calculate(
      localDate: localDate,
      todayOverallScore: todayOverallScore,
      previousSnapshots: await _previousSnapshots(localDate),
    );
  }

  Future<List<DisciplineSnapshot>> _previousSnapshots(String localDate) {
    final today = _parseLocalDate(localDate);
    final start = _localDate(today.subtract(const Duration(days: 29)));
    final end = _localDate(today.subtract(const Duration(days: 1)));
    return snapshotRepository.getRange(start, end);
  }

  List<String> _warnings(HealthSummary health) {
    final warnings = <String>[];
    final hasNoHealthData =
        health.waterMl == 0 &&
        health.sleepMinutes == 0 &&
        health.steps == 0 &&
        !health.smokingTracked &&
        health.weightKg == null &&
        health.latestHeartRate == null;
    if (hasNoHealthData) {
      warnings.add('No health data entered.');
    }
    if (health.waterCompletionPercent < 0.3) {
      warnings.add('Hydration below 30%.');
    }
    if (health.sleepMinutes == 0) {
      warnings.add('No sleep recorded.');
    }
    if (health.smokingReductionSignal == SmokingReductionSignal.higher) {
      warnings.add('Smoking higher than yesterday.');
    }
    if (health.steps == 0) {
      warnings.add('No movement logged.');
    }
    return List<String>.unmodifiable(warnings);
  }

  List<String> _recommendations(HealthSummary health) {
    final recommendations = <String>[];
    if (_closeToTarget(health.waterCompletionPercent) ||
        _closeToTarget(health.stepsCompletionPercent) ||
        _closeToTarget(health.sleepCompletionPercent)) {
      recommendations.add("You are close to today's target.");
    }
    if (health.steps > 0 && health.stepsCompletionPercent < 1) {
      final remainingSteps = health.stepsTarget - health.steps;
      final minutes = (remainingSteps / 100).ceil().clamp(1, 180);
      recommendations.add(
        "Walking for another $minutes minutes will complete today's movement goal.",
      );
    }
    if (health.sleepMinutes == 0) {
      recommendations.add('Logging sleep will complete your recovery record.');
    }
    if (health.waterCompletionPercent < 1) {
      final remaining = (health.waterTargetMl - health.waterMl).clamp(0, 10000);
      recommendations.add('Drink $remaining ml to complete hydration.');
    }
    return List<String>.unmodifiable(recommendations);
  }

  String _nextPriority(HealthSummary health, List<RitualTaskModel> tasks) {
    if (health.waterCompletionPercent < 0.3) {
      return 'Drink water';
    }
    if (health.steps > 0 && health.stepsCompletionPercent < 1) {
      return 'Finish walk';
    }
    if (health.steps == 0) {
      return 'Start movement';
    }
    if (health.sleepMinutes == 0) {
      return 'Log sleep';
    }
    if (!health.smokingTracked) {
      return 'Log smoking if it happened today';
    }
    final pending =
        tasks.where((task) => task.status == TaskStatus.pending).toList()..sort(
          (left, right) => _priorityRank(
            right.priority,
          ).compareTo(_priorityRank(left.priority)),
        );
    if (pending.isNotEmpty) {
      return 'Complete ${pending.first.title}';
    }
    if (health.weightKg == null) {
      return 'Record measurements';
    }
    return 'Maintain discipline';
  }

  bool _closeToTarget(double completion) => completion >= 0.8 && completion < 1;

  int _priorityRank(TaskPriority priority) {
    return switch (priority) {
      TaskPriority.low => 0,
      TaskPriority.normal => 1,
      TaskPriority.high => 2,
      TaskPriority.critical => 3,
    };
  }
}

DateTime _parseLocalDate(String value) {
  final parts = value.split('-').map(int.parse).toList(growable: false);
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

String _localDate(DateTime value) {
  final utc = DateTime.utc(value.year, value.month, value.day);
  return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
}
