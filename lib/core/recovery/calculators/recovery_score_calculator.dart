import '../models/recovery_models.dart';

final class RecoveryScoreCalculator {
  const RecoveryScoreCalculator();

  RecoveryScore calculate({
    required List<RecoveryFactor> factors,
    required RecoveryHistory history,
  }) {
    final totalWeight = factors.fold<double>(
      0,
      (sum, item) => sum + item.weight,
    );
    final double weighted = totalWeight <= 0
        ? 0
        : factors.fold<double>(
                0,
                (sum, item) => sum + (item.score * item.weight),
              ) /
              totalWeight;
    final double consistency = history.snapshots.isEmpty
        ? weighted
        : _score((history.averageScore * 0.7) + (weighted * 0.3));
    final momentum = _momentum(currentScore: weighted, history: history);
    final risk = _score(100 - weighted);
    final readiness = _score(
      (weighted * 0.70) +
          (_factor(factors, RecoveryFactorType.sleep) * 0.12) +
          (_factor(factors, RecoveryFactorType.hydration) * 0.10) +
          (_factor(factors, RecoveryFactorType.workoutIntensity) * 0.08),
    );
    return RecoveryScore(
      overall: _score(weighted),
      readiness: readiness,
      risk: risk,
      consistency: consistency,
      momentum: momentum,
      sleep: _factor(factors, RecoveryFactorType.sleep),
      hydration: _factor(factors, RecoveryFactorType.hydration),
      workoutCompletion: _factor(factors, RecoveryFactorType.workoutCompletion),
      workoutIntensity: _factor(factors, RecoveryFactorType.workoutIntensity),
      nutrition: _factor(factors, RecoveryFactorType.nutrition),
      smoking: _factor(factors, RecoveryFactorType.smoking),
      currentStreak: _factor(factors, RecoveryFactorType.currentStreak),
      discipline: _factor(factors, RecoveryFactorType.discipline),
      recoveryRoutine: _factor(factors, RecoveryFactorType.recoveryRoutine),
      appearance: _factor(factors, RecoveryFactorType.appearance),
    );
  }

  RecoveryStatus status(double score) {
    if (score >= 85) {
      return RecoveryStatus.excellent;
    }
    if (score >= 70) {
      return RecoveryStatus.good;
    }
    if (score >= 50) {
      return RecoveryStatus.moderate;
    }
    if (score >= 30) {
      return RecoveryStatus.poor;
    }
    return RecoveryStatus.critical;
  }

  RecoveryReadiness readiness(RecoveryScore score) {
    final statusValue = status(score.readiness);
    return RecoveryReadiness(
      score: score.readiness,
      status: statusValue,
      downgradeWorkoutIntensity:
          score.readiness < 55 || score.sleep < 45 || score.hydration < 45,
      message: switch (statusValue) {
        RecoveryStatus.excellent =>
          'Body state strongly supports today\'s plan.',
        RecoveryStatus.good => 'Body state supports today\'s execution plan.',
        RecoveryStatus.moderate =>
          'Execution is possible with controlled intensity.',
        RecoveryStatus.poor =>
          'Downgrade intensity and rebuild recovery basics.',
        RecoveryStatus.critical =>
          'Delay intense work and restore sleep, hydration, and fuel.',
      },
    );
  }

  RecoveryTrend trend({
    required double currentScore,
    required RecoveryHistory history,
  }) {
    return history.trendFor(currentScore);
  }

  double _momentum({
    required double currentScore,
    required RecoveryHistory history,
  }) {
    if (history.snapshots.isEmpty) {
      return 50;
    }
    return _score(50 + (currentScore - history.averageScore));
  }

  double _factor(List<RecoveryFactor> factors, RecoveryFactorType type) {
    return factors
        .firstWhere(
          (item) => item.type == type,
          orElse: () => RecoveryFactor(
            type: type,
            label: type.name,
            score: 0,
            weight: 0,
            target: 0,
            actual: 0,
            unit: 'score',
            message: 'Missing factor.',
          ),
        )
        .score;
  }

  double _score(double value) => value.clamp(0, 100).toDouble();
}
