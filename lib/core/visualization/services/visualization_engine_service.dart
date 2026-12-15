import '../../discipline/discipline.dart';
import '../../health_engine/health_engine.dart';
import '../../insights/insights.dart';
import '../../recovery/recovery.dart';
import '../../transformation/transformation.dart';
import '../calculators/visualization_calculator.dart';
import '../models/visualization_models.dart';
import '../validators/visualization_validator.dart';

final class VisualizationEngineService {
  const VisualizationEngineService();

  VisualizationState buildDashboardState({
    DateTime? generatedAt,
    TransformationSnapshot? transformation,
    RecoverySnapshot? recovery,
    DisciplineSnapshot? discipline,
    HealthSummary? health,
    InsightSnapshot? insights,
  }) {
    final cards = <VisualizationCard>[
      _warningsCard(
        transformation: transformation,
        recovery: recovery,
        discipline: discipline,
        health: health,
        insights: insights,
      ),
      _recommendationsCard(
        transformation: transformation,
        recovery: recovery,
        discipline: discipline,
        health: health,
        insights: insights,
      ),
      _latestInsightCard(insights),
    ];

    return VisualizationState(
      generatedAt: generatedAt ?? DateTime.now().toUtc(),
      kpis: <VisualizationKpi>[
        scoreKpi(
          label: 'Transformation',
          score: transformation?.overallTransformationScore,
          helper: transformation?.riskLevel.label ?? 'Awaiting snapshot',
        ),
        scoreKpi(
          label: 'Recovery',
          score: recovery?.score.overall,
          helper: recovery == null
              ? 'Awaiting snapshot'
              : _recoveryStatusLabel(recovery.status),
        ),
        scoreKpi(
          label: 'Discipline',
          score: discipline?.overallScore,
          helper: discipline?.nextPriority ?? 'Awaiting snapshot',
        ),
        percentKpi(
          label: 'Health',
          percent: health?.overallHealthCompletionPercent,
          helper: health?.localDate ?? 'Awaiting summary',
        ),
      ],
      gauges: <VisualizationGauge>[
        if (transformation != null)
          scoreGauge(
            label: 'Transformation score',
            score: transformation.overallTransformationScore,
            helper: transformation.riskLevel.message,
          ),
        if (recovery != null)
          scoreGauge(
            label: 'Recovery score',
            score: recovery.score.overall,
            helper: recovery.readiness.message,
          ),
        if (discipline != null)
          scoreGauge(
            label: 'Discipline score',
            score: discipline.overallScore,
            helper: discipline.nextPriority,
          ),
      ],
      rings: <VisualizationRing>[
        if (health != null)
          percentRing(
            label: 'Health',
            percent: health.overallHealthCompletionPercent,
            helper: 'Overall health completion',
          ),
        if (health != null)
          percentRing(
            label: 'Hydration',
            percent: health.waterCompletionPercent,
            helper: '${health.waterMl} of ${health.waterTargetMl} ml',
          ),
        if (health != null)
          percentRing(
            label: 'Sleep',
            percent: health.sleepCompletionPercent,
            helper:
                '${health.sleepMinutes} of ${health.sleepTargetMinutes} minutes',
          ),
      ],
      metrics: <VisualizationMetric>[
        if (health != null)
          metric(
            label: 'Steps',
            value: health.steps.toDouble(),
            displayValue: health.steps.toString(),
            unit: 'steps',
            percent: health.stepsCompletionPercent,
            helper: 'Target ${health.stepsTarget}',
          ),
        if (discipline != null)
          metric(
            label: 'Current streak',
            value: discipline.currentStreak.toDouble(),
            displayValue: '${discipline.currentStreak}',
            unit: 'days',
            percent: discipline.currentStreak / 7,
            helper: 'Longest ${discipline.longestStreak}',
          ),
      ],
      trends: <VisualizationTrend>[
        if (transformation != null)
          VisualizationTrend(
            label: 'Momentum',
            direction: _trendDirection(transformation.momentumScore),
            summary:
                'Transformation momentum is '
                '${VisualizationCalculator.scoreLabel(transformation.momentumScore)}.',
            severity: VisualizationCalculator.severityForScore(
              transformation.momentumScore,
            ),
            currentValue: transformation.momentumScore,
          ),
        if (recovery != null)
          VisualizationTrend(
            label: 'Recovery trend',
            direction: _recoveryTrendLabel(recovery.trend),
            summary: recovery.nextRecoveryAction,
            severity: VisualizationCalculator.severityForScore(
              recovery.score.momentum,
            ),
            currentValue: recovery.score.momentum,
          ),
        if (insights != null)
          VisualizationTrend(
            label: 'Insights trend',
            direction: _insightTrendLabel(insights.summary.sevenDayTrend),
            summary: insights.summary.message,
            severity: _insightSeverity(insights.topSeverity),
            currentValue: insights.summary.currentStreak.toDouble(),
          ),
      ],
      timeline: <VisualizationTimelineItem>[
        if (transformation != null)
          VisualizationTimelineItem(
            title: transformation.nextBestAction.title,
            detail: transformation.nextBestAction.description,
            severity: VisualizationCalculator.severityForScore(
              transformation.readinessScore,
            ),
            source: transformation.nextBestAction.source,
          ),
        if (recovery != null)
          VisualizationTimelineItem(
            title: 'Recovery action',
            detail: recovery.nextRecoveryAction,
            severity: VisualizationCalculator.severityForScore(
              recovery.readiness.score,
            ),
            source: 'recovery',
          ),
        if (discipline != null && discipline.recommendations.isNotEmpty)
          VisualizationTimelineItem(
            title: discipline.recommendations.first,
            detail: discipline.nextPriority,
            severity: VisualizationCalculator.severityForScore(
              discipline.overallScore,
            ),
            source: 'discipline',
          ),
      ],
      cards: cards,
    );
  }

  VisualizationKpi scoreKpi({
    required String label,
    required double? score,
    required String helper,
  }) {
    return VisualizationKpi(
      label: label,
      value: VisualizationCalculator.scoreLabel(score),
      helper: helper,
      severity: VisualizationCalculator.severityForScore(score),
    );
  }

  VisualizationKpi percentKpi({
    required String label,
    required double? percent,
    required String helper,
  }) {
    return VisualizationKpi(
      label: label,
      value: percent == null
          ? 'Pending'
          : VisualizationCalculator.percentLabel(percent),
      helper: helper,
      severity: VisualizationCalculator.severityForPercent(percent),
    );
  }

  VisualizationGauge scoreGauge({
    required String label,
    required double score,
    String? helper,
  }) {
    return VisualizationGauge(
      label: label,
      score: VisualizationValidator.score(score),
      percent: VisualizationCalculator.scorePercent(score),
      severity: VisualizationCalculator.severityForScore(score),
      helper: helper,
    );
  }

  VisualizationRing percentRing({
    required String label,
    required double percent,
    String? helper,
  }) {
    final clamped = VisualizationValidator.percent(percent);
    return VisualizationRing(
      label: label,
      percent: clamped,
      valueLabel: VisualizationCalculator.percentLabel(clamped),
      severity: VisualizationCalculator.severityForPercent(clamped),
      helper: helper,
    );
  }

  VisualizationMetric metric({
    required String label,
    required double value,
    required String displayValue,
    required String unit,
    required double percent,
    String? helper,
  }) {
    final clamped = VisualizationValidator.percent(percent);
    return VisualizationMetric(
      label: label,
      value: value,
      displayValue: displayValue,
      unit: unit,
      percent: clamped,
      severity: VisualizationCalculator.severityForPercent(clamped),
      helper: helper,
    );
  }

  VisualizationCard _warningsCard({
    required TransformationSnapshot? transformation,
    required RecoverySnapshot? recovery,
    required DisciplineSnapshot? discipline,
    required HealthSummary? health,
    required InsightSnapshot? insights,
  }) {
    final warnings = <String>[
      if (transformation != null)
        ...transformation.warnings.map((item) => item.message),
      if (recovery != null) ...recovery.warnings.map((item) => item.message),
      if (discipline != null) ...discipline.warnings,
      if (health != null) ...health.warnings,
      if (insights != null) ...insights.warnings.map((item) => item.message),
    ];
    return VisualizationCard(
      title: 'Warnings',
      body: warnings.isEmpty ? 'No warnings' : warnings.take(3).join('\n'),
      severity: warnings.isEmpty
          ? VisualizationSeverity.success
          : VisualizationSeverity.warning,
    );
  }

  VisualizationCard _recommendationsCard({
    required TransformationSnapshot? transformation,
    required RecoverySnapshot? recovery,
    required DisciplineSnapshot? discipline,
    required HealthSummary? health,
    required InsightSnapshot? insights,
  }) {
    final recommendations = <String>[
      if (transformation != null)
        ...transformation.recommendations.map(
          (item) => '${item.title}: ${item.message}',
        ),
      if (recovery != null)
        ...recovery.recommendations.map(
          (item) => '${item.title}: ${item.message}',
        ),
      if (discipline != null) ...discipline.recommendations,
      if (health != null) ...health.recommendations,
      if (insights != null)
        ...insights.recommendations.map(
          (item) => '${item.title}: ${item.message}',
        ),
    ];
    return VisualizationCard(
      title: 'Recommendations',
      body: recommendations.isEmpty
          ? 'No recommendations'
          : recommendations.take(3).join('\n'),
      severity: recommendations.isEmpty
          ? VisualizationSeverity.stable
          : VisualizationSeverity.caution,
    );
  }

  VisualizationCard _latestInsightCard(InsightSnapshot? insights) {
    final insight = insights?.insights.isEmpty ?? true
        ? null
        : insights!.insights.first;
    return VisualizationCard(
      title: 'Latest Insight',
      body: insight?.message ?? 'No material pattern changes detected.',
      helper: insight?.title,
      severity: insight == null
          ? VisualizationSeverity.neutral
          : _insightSeverity(insight.severity),
      source: insight?.category.name,
    );
  }
}

VisualizationSeverity _insightSeverity(InsightSeverity severity) {
  return switch (severity) {
    InsightSeverity.info => VisualizationSeverity.neutral,
    InsightSeverity.low => VisualizationSeverity.stable,
    InsightSeverity.medium => VisualizationSeverity.caution,
    InsightSeverity.high => VisualizationSeverity.warning,
    InsightSeverity.critical => VisualizationSeverity.critical,
  };
}

String _trendDirection(double score) {
  if (score >= 70) {
    return 'Rising';
  }
  if (score >= 50) {
    return 'Steady';
  }
  return 'Falling';
}

String _recoveryTrendLabel(RecoveryTrend trend) {
  return switch (trend) {
    RecoveryTrend.rising => 'Rising',
    RecoveryTrend.steady => 'Steady',
    RecoveryTrend.falling => 'Falling',
  };
}

String _insightTrendLabel(InsightTrend trend) {
  return switch (trend) {
    InsightTrend.improving => 'Improving',
    InsightTrend.stable => 'Stable',
    InsightTrend.declining => 'Declining',
  };
}

String _recoveryStatusLabel(RecoveryStatus status) {
  return switch (status) {
    RecoveryStatus.excellent => 'Excellent',
    RecoveryStatus.good => 'Good',
    RecoveryStatus.moderate => 'Moderate',
    RecoveryStatus.poor => 'Poor',
    RecoveryStatus.critical => 'Critical',
  };
}
