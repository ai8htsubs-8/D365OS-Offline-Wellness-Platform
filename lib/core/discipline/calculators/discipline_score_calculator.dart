import 'dart:math' as math;

import '../../database/enums/database_enums.dart';
import '../../database/models/ritual_task_model.dart';
import '../../health_engine/health_engine.dart';
import '../models/discipline_snapshot.dart';

final class DisciplineScoreWeights {
  const DisciplineScoreWeights({
    required this.movement,
    required this.hydration,
    required this.sleep,
    required this.nutrition,
    required this.recovery,
    required this.appearance,
    required this.smoking,
    required this.routine,
    required this.mission,
    required this.completion,
    required this.consistency,
  });

  static const defaults = DisciplineScoreWeights(
    movement: 0.16,
    hydration: 0.14,
    sleep: 0.14,
    nutrition: 0.09,
    recovery: 0.08,
    appearance: 0.07,
    smoking: 0.10,
    routine: 0.11,
    mission: 0.08,
    completion: 0.06,
    consistency: 0.02,
  );

  final double movement;
  final double hydration;
  final double sleep;
  final double nutrition;
  final double recovery;
  final double appearance;
  final double smoking;
  final double routine;
  final double mission;
  final double completion;
  final double consistency;

  double weightedOverall(DisciplineSnapshot snapshot) {
    final totalWeight =
        movement +
        hydration +
        sleep +
        nutrition +
        recovery +
        appearance +
        smoking +
        routine +
        mission +
        completion +
        consistency;
    if (totalWeight <= 0) {
      return 0;
    }
    return _boundedScore(
      ((snapshot.movementScore * movement) +
              (snapshot.hydrationScore * hydration) +
              (snapshot.sleepScore * sleep) +
              (snapshot.nutritionScore * nutrition) +
              (snapshot.recoveryScore * recovery) +
              (snapshot.appearanceScore * appearance) +
              (snapshot.smokingScore * smoking) +
              (snapshot.routineScore * routine) +
              (snapshot.missionScore * mission) +
              (snapshot.completionScore * completion) +
              (snapshot.consistencyScore * consistency)) /
          totalWeight,
    );
  }
}

final class DisciplineScoreCalculator {
  const DisciplineScoreCalculator();

  double completionScore(double completion) => _boundedScore(completion * 100);

  double smokingScore(HealthSummary summary) {
    if (!summary.smokingTracked) {
      return 50;
    }
    return switch (summary.smokingReductionSignal) {
      SmokingReductionSignal.lower => 100,
      SmokingReductionSignal.same => 75,
      SmokingReductionSignal.higher => 35,
      SmokingReductionSignal.noPreviousData => 70,
    };
  }

  double taskCompletionScore(
    List<RitualTaskModel> tasks, {
    Set<TaskCategory>? categories,
  }) {
    final eligible = categories == null
        ? tasks
        : tasks.where((task) => categories.contains(task.category)).toList();
    if (eligible.isEmpty) {
      return 0;
    }
    final completed = eligible
        .where((task) => task.status == TaskStatus.completed)
        .length;
    return completionScore(completed / eligible.length);
  }

  double missionScore(List<RitualTaskModel> tasks) {
    final missionCritical = tasks
        .where(
          (task) =>
              task.priority == TaskPriority.critical ||
              task.priority == TaskPriority.high,
        )
        .toList();
    return missionCritical.isEmpty
        ? taskCompletionScore(tasks)
        : taskCompletionScore(missionCritical);
  }
}

final class DisciplineConsistencyCalculator {
  const DisciplineConsistencyCalculator({this.successThreshold = 70});

  final double successThreshold;

  DisciplineConsistency calculate({
    required String localDate,
    required double todayOverallScore,
    required List<DisciplineSnapshot> previousSnapshots,
  }) {
    final today = _parseLocalDate(localDate);
    final successByDate = <String, bool>{
      for (final snapshot in previousSnapshots)
        snapshot.date: snapshot.overallScore >= successThreshold,
      localDate: todayOverallScore >= successThreshold,
    };
    final lastSeven = _windowDates(today, 7);
    final lastThirty = _windowDates(today, 30);
    final sevenPresent = lastSeven.where(successByDate.containsKey).toList();
    final thirtyPresent = lastThirty.where(successByDate.containsKey).toList();

    return DisciplineConsistency(
      todaySuccess: todayOverallScore >= successThreshold,
      sevenDaySuccessRate: _successRate(sevenPresent, successByDate),
      thirtyDaySuccessRate: _successRate(thirtyPresent, successByDate),
      currentStreak: _currentStreak(today, successByDate),
      longestStreak: _longestStreak(successByDate),
    );
  }

  List<String> _windowDates(DateTime endDate, int length) {
    return <String>[
      for (var offset = length - 1; offset >= 0; offset--)
        _localDate(endDate.subtract(Duration(days: offset))),
    ];
  }

  double _successRate(List<String> dates, Map<String, bool> successByDate) {
    if (dates.isEmpty) {
      return 0;
    }
    final successes = dates
        .where((date) => successByDate[date] ?? false)
        .length;
    return successes / dates.length;
  }

  int _currentStreak(DateTime today, Map<String, bool> successByDate) {
    var streak = 0;
    var cursor = today;
    while (successByDate[_localDate(cursor)] ?? false) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int _longestStreak(Map<String, bool> successByDate) {
    final dates = successByDate.keys.toList()..sort();
    var longest = 0;
    var current = 0;
    DateTime? previous;
    for (final date in dates) {
      final currentDate = _parseLocalDate(date);
      final contiguous =
          previous == null || currentDate.difference(previous).inDays == 1;
      if (!contiguous) {
        current = 0;
      }
      if (successByDate[date] ?? false) {
        current++;
        longest = math.max(longest, current);
      } else {
        current = 0;
      }
      previous = currentDate;
    }
    return longest;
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

double _boundedScore(double value) => value.clamp(0, 100).toDouble();
