import 'package:d365_ritual_os/core/discipline/discipline.dart';
import 'package:d365_ritual_os/core/health_engine/health_engine.dart';
import 'package:d365_ritual_os/core/insights/insights.dart';
import 'package:d365_ritual_os/core/recovery/recovery.dart';
import 'package:d365_ritual_os/core/transformation/transformation.dart';
import 'package:d365_ritual_os/core/visualization/visualization.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('creates immutable visualization models', () {
    const metric = VisualizationMetric(
      label: 'Steps',
      value: 7200,
      displayValue: '7,200',
      unit: 'steps',
      percent: 0.9,
      severity: VisualizationSeverity.success,
    );
    const kpi = VisualizationKpi(
      label: 'Transformation',
      value: '84%',
      helper: 'Overall score',
      severity: VisualizationSeverity.success,
    );
    final state = VisualizationState(
      generatedAt: DateTime.utc(2026, 7, 8),
      metrics: const <VisualizationMetric>[metric],
      kpis: const <VisualizationKpi>[kpi],
    );

    expect(metric.label, 'Steps');
    expect(metric.percent, 0.9);
    expect(state.kpis.single.label, 'Transformation');
    expect(() => state.kpis.add(kpi), throwsUnsupportedError);
  });

  test('maps scores to visualization severities', () {
    expect(
      VisualizationCalculator.severityForScore(91),
      VisualizationSeverity.success,
    );
    expect(
      VisualizationCalculator.severityForScore(73),
      VisualizationSeverity.stable,
    );
    expect(
      VisualizationCalculator.severityForScore(58),
      VisualizationSeverity.caution,
    );
    expect(
      VisualizationCalculator.severityForScore(34),
      VisualizationSeverity.warning,
    );
    expect(
      VisualizationCalculator.severityForScore(12),
      VisualizationSeverity.critical,
    );
    expect(
      VisualizationCalculator.severityForScore(null),
      VisualizationSeverity.neutral,
    );
  });

  test('clamps percentages and score percentages for display', () {
    expect(VisualizationCalculator.clampPercent(-0.2), 0);
    expect(VisualizationCalculator.clampPercent(0.64), 0.64);
    expect(VisualizationCalculator.clampPercent(1.4), 1);
    expect(VisualizationCalculator.scorePercent(-10), 0);
    expect(VisualizationCalculator.scorePercent(82), 0.82);
    expect(VisualizationCalculator.scorePercent(142), 1);
  });

  test('converts engine outputs into dashboard visualization models', () {
    const service = VisualizationEngineService();

    final state = service.buildDashboardState(
      generatedAt: DateTime.utc(2026, 7, 8),
      transformation: _transformationSnapshot(score: 84),
      recovery: _recoverySnapshot(score: 61),
      discipline: _disciplineSnapshot(score: 76),
      health: _healthSummary(score: 0.72),
      insights: _insightSnapshot(),
    );

    expect(
      state.kpis.map((item) => item.label),
      containsAll(<String>[
        'Transformation',
        'Recovery',
        'Discipline',
        'Health',
      ]),
    );
    expect(
      state.gauges
          .firstWhere((item) => item.label == 'Transformation score')
          .score,
      84,
    );
    expect(
      state.rings.firstWhere((item) => item.label == 'Health').percent,
      0.72,
    );
    expect(
      state.cards.map((item) => item.title),
      containsAll(<String>['Warnings', 'Recommendations', 'Latest Insight']),
    );
    expect(
      state.timeline.map((item) => item.title),
      contains('Focus hydration'),
    );
  });
}

DisciplineSnapshot _disciplineSnapshot({required double score}) {
  return DisciplineSnapshot(
    date: '2026-07-08',
    overallScore: score,
    movementScore: 72,
    hydrationScore: 65,
    sleepScore: 78,
    nutritionScore: 74,
    recoveryScore: 62,
    appearanceScore: 80,
    smokingScore: 90,
    routineScore: 76,
    missionScore: 81,
    completionScore: 77,
    consistencyScore: 75,
    warnings: const <String>['Hydration below target.'],
    recommendations: const <String>['Focus hydration'],
    nextPriority: 'Hydration',
    todaySuccess: true,
    sevenDaySuccessRate: 0.71,
    thirtyDaySuccessRate: 0.68,
    currentStreak: 4,
    longestStreak: 9,
  );
}

HealthSummary _healthSummary({required double score}) {
  return HealthSummary(
    localDate: '2026-07-08',
    steps: 7200,
    stepsTarget: 8000,
    stepsCompletionPercent: 0.9,
    distanceKm: 5.2,
    caloriesBurned: 280,
    waterMl: 2100,
    waterTargetMl: 3000,
    waterCompletionPercent: 0.7,
    sleepMinutes: 390,
    sleepTargetMinutes: 420,
    sleepCompletionPercent: 0.93,
    sleepQuality: SleepQuality.good,
    cigaretteCount: 0,
    smokingTracked: true,
    smokingReductionSignal: SmokingReductionSignal.lower,
    weightKg: 84,
    waistIn: 34,
    chestIn: 40,
    bicepsIn: 14,
    neckIn: 15,
    bodyFatPercent: 18,
    latestHeartRate: 72,
    latestRestingHeartRate: 58,
    latestSpo2: 98,
    latestStress: 32,
    latestHrv: 54,
    nutritionCompletionPercent: 0.8,
    overallHealthCompletionPercent: score,
    warnings: const <String>['Water is behind target.'],
    recommendations: const <String>['Add one hydration block.'],
  );
}

RecoverySnapshot _recoverySnapshot({required double score}) {
  return RecoverySnapshot(
    localDate: '2026-07-08',
    score: RecoveryScore(
      overall: score,
      readiness: score,
      risk: 100 - score,
      consistency: 68,
      momentum: 64,
      sleep: 70,
      hydration: 55,
      workoutCompletion: 75,
      workoutIntensity: 65,
      nutrition: 72,
      smoking: 90,
      currentStreak: 71,
      discipline: 76,
      recoveryRoutine: 58,
      appearance: 80,
    ),
    readiness: RecoveryReadiness(
      score: score,
      status: RecoveryStatus.moderate,
      message: 'Moderate readiness.',
      downgradeWorkoutIntensity: false,
    ),
    status: RecoveryStatus.moderate,
    category: RecoveryStatus.moderate,
    factors: const <RecoveryFactor>[],
    warnings: const <RecoveryWarning>[
      RecoveryWarning(title: 'Hydration', message: 'Water is below target.'),
    ],
    recommendations: const <RecoveryRecommendation>[
      RecoveryRecommendation(
        title: 'Recovery routine',
        message: 'Complete evening recovery.',
      ),
    ],
    nextRecoveryAction: 'Complete evening recovery.',
    trend: RecoveryTrend.rising,
  );
}

TransformationSnapshot _transformationSnapshot({required double score}) {
  return TransformationSnapshot(
    date: '2026-07-08',
    overallTransformationScore: score,
    disciplineScore: 76,
    healthScore: 72,
    exerciseScore: 80,
    nutritionScore: 74,
    recoveryScore: 61,
    appearanceScore: 82,
    adherenceScore: 77,
    momentumScore: 79,
    readinessScore: 66,
    riskLevel: const TransformationRisk(
      level: TransformationRiskLevel.moderate,
      label: 'Moderate',
      message: 'One signal needs attention.',
    ),
    nextBestAction: const TransformationNextAction(
      title: 'Focus hydration',
      description: 'Close the hydration gap before training.',
      source: 'transformation',
      priority: 1,
    ),
    warnings: const <TransformationSignal>[
      TransformationSignal(
        title: 'Readiness',
        message: 'Readiness is under the strong threshold.',
        source: 'transformation',
      ),
    ],
    recommendations: const <TransformationRecommendation>[
      TransformationRecommendation(
        title: 'Hydration',
        message: 'Add water before the next workout.',
        priority: 1,
      ),
    ],
  );
}

InsightSnapshot _insightSnapshot() {
  return InsightSnapshot(
    localDate: '2026-07-08',
    insights: const <Insight>[
      Insight(
        title: 'Hydration pattern',
        message: 'Hydration is the current bottleneck.',
        category: InsightCategory.health,
        severity: InsightSeverity.medium,
        trend: InsightTrend.stable,
      ),
    ],
    patterns: const <InsightPattern>[],
    summary: const InsightSummary(
      localDate: '2026-07-08',
      sevenDayTrend: InsightTrend.stable,
      thirtyDayTrend: InsightTrend.improving,
      currentStreak: 4,
      message: 'Consistency is stable.',
    ),
    warnings: const <InsightWarning>[
      InsightWarning(
        title: 'Hydration',
        message: 'Hydration trend needs attention.',
        category: InsightCategory.health,
        severity: InsightSeverity.medium,
      ),
    ],
    recommendations: const <InsightRecommendation>[
      InsightRecommendation(
        title: 'Hydration',
        message: 'Increase water intake earlier in the day.',
        category: InsightCategory.health,
      ),
    ],
  );
}
