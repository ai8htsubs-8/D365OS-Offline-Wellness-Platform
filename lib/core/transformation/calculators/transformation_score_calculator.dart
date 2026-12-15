import '../../discipline/discipline.dart';
import '../../exercise/exercise.dart';
import '../../health_engine/health_engine.dart';
import '../../nutrition/nutrition.dart';
import '../models/transformation_models.dart';

final class TransformationScoreCalculator {
  const TransformationScoreCalculator();

  TransformationScore calculateScore({
    required DisciplineSnapshot disciplineSnapshot,
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    required List<WorkoutSession> workoutSessions,
    required TransformationMomentum momentum,
    double? recoveryScoreOverride,
    double? appearanceScoreOverride,
  }) {
    final discipline = _score(disciplineSnapshot.overallScore);
    final health = _score(healthSummary.overallHealthCompletionPercent * 100);
    final exercise = exerciseScore(workoutSessions);
    final nutrition = _score(nutritionSummary.score);
    final recovery = _score(
      recoveryScoreOverride ??
          recoveryScore(
            healthSummary: healthSummary,
            nutritionSummary: nutritionSummary,
            workoutSessions: workoutSessions,
          ),
    );
    final appearance = _score(
      appearanceScoreOverride ?? disciplineSnapshot.appearanceScore,
    );
    final adherence = _score(disciplineSnapshot.completionScore);
    final readinessResult = readiness(
      disciplineSnapshot: disciplineSnapshot,
      healthSummary: healthSummary,
      nutritionSummary: nutritionSummary,
      workoutSessions: workoutSessions,
      recoveryScoreOverride: recoveryScoreOverride,
    );
    final overall =
        (discipline * 0.20) +
        (health * 0.18) +
        (exercise * 0.14) +
        (nutrition * 0.14) +
        (recovery * 0.10) +
        (appearance * 0.10) +
        (adherence * 0.09) +
        (momentum.score * 0.05);
    return TransformationScore(
      overall: _score(overall),
      discipline: discipline,
      health: health,
      exercise: exercise,
      nutrition: nutrition,
      recovery: recovery,
      appearance: appearance,
      adherence: adherence,
      momentum: _score(momentum.score),
      readiness: readinessResult.score,
    );
  }

  double exerciseScore(List<WorkoutSession> sessions) {
    if (sessions.isEmpty) {
      return 0;
    }
    final scores = sessions.map((session) {
      final summary = session.summary;
      final completion = summary.totalExercises <= 0
          ? 0.0
          : (summary.completedExercises / summary.totalExercises) * 100;
      return switch (session.status) {
        WorkoutSessionStatus.completed => _score(
          completion <= 0 ? 100 : completion,
        ),
        WorkoutSessionStatus.active => _score(
          completion <= 0 ? 50 : completion,
        ),
        WorkoutSessionStatus.planned => 25.0,
        WorkoutSessionStatus.skipped => 0.0,
      };
    });
    return _score(
      scores.fold<double>(0, (max, item) => item > max ? item : max),
    );
  }

  double recoveryScore({
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    required List<WorkoutSession> workoutSessions,
  }) {
    final sleep = _score(healthSummary.sleepCompletionPercent * 100);
    final hydration = _score(healthSummary.waterCompletionPercent * 100);
    final nutrition = _score(nutritionSummary.score);
    final workoutRecovery = _workoutRecoveryScore(workoutSessions);
    return _score(
      (sleep * 0.45) +
          (hydration * 0.30) +
          (nutrition * 0.15) +
          (workoutRecovery * 0.10),
    );
  }

  TransformationReadiness readiness({
    required DisciplineSnapshot disciplineSnapshot,
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    required List<WorkoutSession> workoutSessions,
    double? recoveryScoreOverride,
  }) {
    final recovery = _score(
      recoveryScoreOverride ??
          recoveryScore(
            healthSummary: healthSummary,
            nutritionSummary: nutritionSummary,
            workoutSessions: workoutSessions,
          ),
    );
    final consistency = _score(disciplineSnapshot.consistencyScore);
    final health = _score(healthSummary.overallHealthCompletionPercent * 100);
    final adherence = _score(disciplineSnapshot.completionScore);
    final score = _score(
      (recovery * 0.55) +
          (health * 0.20) +
          (consistency * 0.15) +
          (adherence * 0.10),
    );
    return TransformationReadiness(
      score: score,
      recoveryScore: recovery,
      message: score >= 75
          ? 'Ready to execute today.'
          : score >= 50
          ? 'Stable, with foundations to tighten.'
          : 'Reset hydration, recovery, and basic execution first.',
    );
  }

  TransformationMomentum momentum({
    required double currentScore,
    required List<double> previousScores,
  }) {
    if (previousScores.isEmpty) {
      return TransformationMomentum(
        score: 50,
        trend: TransformationTrend.steady,
        weeklyAverage: _score(currentScore),
        delta: 0,
      );
    }
    final weeklyAverage =
        previousScores.fold<double>(0, (sum, item) => sum + item) /
        previousScores.length;
    final delta = currentScore - weeklyAverage;
    final trend = delta >= 5
        ? TransformationTrend.rising
        : delta <= -5
        ? TransformationTrend.falling
        : TransformationTrend.steady;
    return TransformationMomentum(
      score: _score(50 + delta),
      trend: trend,
      weeklyAverage: double.parse(weeklyAverage.toStringAsFixed(2)),
      delta: double.parse(delta.toStringAsFixed(2)),
    );
  }

  TransformationRisk risk({
    required double overallScore,
    required TransformationReadiness readiness,
    required List<TransformationSignal> warnings,
  }) {
    final level = _riskLevel(
      overallScore: overallScore,
      readinessScore: readiness.score,
      warningCount: warnings.length,
    );
    return TransformationRisk(
      level: level,
      label: _riskLabel(level),
      message: _riskMessage(level),
    );
  }

  TransformationNextAction nextAction({
    required DisciplineSnapshot disciplineSnapshot,
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    required List<WorkoutSession> workoutSessions,
  }) {
    if (healthSummary.waterCompletionPercent < 0.3) {
      return const TransformationNextAction(
        title: 'Drink water',
        description: 'Hydration is the first transformation recovery gate.',
        source: 'health',
        priority: 0,
      );
    }
    if (healthSummary.sleepMinutes == 0) {
      return const TransformationNextAction(
        title: 'Log sleep',
        description: 'Recovery readiness is unknown until sleep is recorded.',
        source: 'health',
        priority: 1,
      );
    }
    if (nutritionSummary.score < 45) {
      return const TransformationNextAction(
        title: 'Add protein',
        description: 'Nutrition support is behind today.',
        source: 'nutrition',
        priority: 2,
      );
    }
    if (exerciseScore(workoutSessions) == 0) {
      return const TransformationNextAction(
        title: 'Start movement',
        description: 'Complete the planned workout or movement block.',
        source: 'exercise',
        priority: 3,
      );
    }
    return TransformationNextAction(
      title: disciplineSnapshot.nextPriority,
      description: 'Continue the highest-priority discipline action.',
      source: 'discipline',
      priority: 4,
    );
  }

  TransformationRiskLevel _riskLevel({
    required double overallScore,
    required double readinessScore,
    required int warningCount,
  }) {
    if (readinessScore < 30 || warningCount >= 5) {
      return TransformationRiskLevel.critical;
    }
    if (readinessScore < 50 || overallScore < 45) {
      return TransformationRiskLevel.high;
    }
    if (readinessScore < 70 || overallScore < 65) {
      return TransformationRiskLevel.moderate;
    }
    return TransformationRiskLevel.low;
  }

  double _workoutRecoveryScore(List<WorkoutSession> sessions) {
    if (sessions.isEmpty) {
      return 70;
    }
    if (sessions.any(
      (session) => session.plan.recoveryStatus == RecoveryStatus.recovery,
    )) {
      return 55;
    }
    if (sessions.any(
      (session) => session.plan.recoveryStatus == RecoveryStatus.light,
    )) {
      return 75;
    }
    return 90;
  }

  double _score(double value) => value.clamp(0, 100).toDouble();

  String _riskLabel(TransformationRiskLevel level) {
    return switch (level) {
      TransformationRiskLevel.low => 'Low',
      TransformationRiskLevel.moderate => 'Moderate',
      TransformationRiskLevel.high => 'High',
      TransformationRiskLevel.critical => 'Critical',
    };
  }

  String _riskMessage(TransformationRiskLevel level) {
    return switch (level) {
      TransformationRiskLevel.low => 'Transformation signals are stable.',
      TransformationRiskLevel.moderate =>
        'One or more transformation signals needs attention.',
      TransformationRiskLevel.high =>
        'Readiness or adherence is materially behind today.',
      TransformationRiskLevel.critical =>
        'Multiple daily foundations are missing and require immediate reset.',
    };
  }
}
