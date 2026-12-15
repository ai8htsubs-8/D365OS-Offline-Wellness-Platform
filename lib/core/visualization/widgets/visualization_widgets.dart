import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../calculators/visualization_calculator.dart';
import '../models/visualization_models.dart';

final class KpiCard extends StatelessWidget {
  const KpiCard({required this.kpi, this.icon, super.key});

  final VisualizationKpi kpi;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return _VisualizationSurface(
      severity: kpi.severity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _HeaderRow(
            icon: icon ?? Icons.insights_outlined,
            title: kpi.label,
            severity: kpi.severity,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(kpi.value, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(kpi.helper, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

final class ProgressRing extends StatelessWidget {
  const ProgressRing({required this.ring, this.size = 76, super.key});

  final VisualizationRing ring;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(Theme.of(context).colorScheme, ring.severity);
    return _VisualizationSurface(
      severity: ring.severity,
      child: Row(
        children: <Widget>[
          SizedBox.square(
            dimension: size,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CircularProgressIndicator(
                  value: VisualizationCalculator.clampPercent(ring.percent),
                  strokeWidth: 7,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.outlineVariant.withValues(alpha: 0.32),
                  color: color,
                ),
                Center(
                  child: Text(
                    ring.valueLabel,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  ring.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (ring.helper != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ring.helper!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class ScoreGauge extends StatelessWidget {
  const ScoreGauge({required this.gauge, this.icon, super.key});

  final VisualizationGauge gauge;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return _VisualizationSurface(
      severity: gauge.severity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _HeaderRow(
            icon: icon ?? Icons.speed_outlined,
            title: gauge.label,
            severity: gauge.severity,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: LinearProgressIndicator(
                    value: VisualizationCalculator.clampPercent(gauge.percent),
                    minHeight: 10,
                    color: _severityColor(
                      Theme.of(context).colorScheme,
                      gauge.severity,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                VisualizationCalculator.scoreLabel(gauge.score),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          if (gauge.helper != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(gauge.helper!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

final class TrendSummaryCard extends StatelessWidget {
  const TrendSummaryCard({required this.trend, super.key});

  final VisualizationTrend trend;

  @override
  Widget build(BuildContext context) {
    return _VisualizationSurface(
      severity: trend.severity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _HeaderRow(
            icon: Icons.timeline_outlined,
            title: trend.label,
            severity: trend.severity,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(trend.direction, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(trend.summary, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

final class TimelinePreview extends StatelessWidget {
  const TimelinePreview({required this.items, super.key});

  final List<VisualizationTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    return _VisualizationSurface(
      severity: items.isEmpty
          ? VisualizationSeverity.neutral
          : items.first.severity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Timeline', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (items.isEmpty)
            Text(
              'No timeline items',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final item in items.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(
                        Icons.radio_button_checked,
                        size: AppIconSizes.sm,
                        color: _severityColor(
                          Theme.of(context).colorScheme,
                          item.severity,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.title,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.detail,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

final class SeverityBadge extends StatelessWidget {
  const SeverityBadge({required this.severity, this.label, super.key});

  final VisualizationSeverity severity;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = _severityColor(scheme, severity);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.42)),
      ),
      child: Text(
        label ?? _severityLabel(severity),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
      ),
    );
  }
}

final class MetricTile extends StatelessWidget {
  const MetricTile({required this.metric, this.icon, super.key});

  final VisualizationMetric metric;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return _VisualizationSurface(
      severity: metric.severity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _HeaderRow(
            icon: icon ?? Icons.dashboard_outlined,
            title: metric.label,
            severity: metric.severity,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            metric.unit.isEmpty
                ? metric.displayValue
                : '${metric.displayValue} ${metric.unit}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (metric.helper != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(metric.helper!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

final class InsightTile extends StatelessWidget {
  const InsightTile({required this.card, this.icon, super.key});

  final VisualizationCard card;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return _VisualizationSurface(
      severity: card.severity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _HeaderRow(
            icon: icon ?? Icons.tips_and_updates_outlined,
            title: card.title,
            severity: card.severity,
          ),
          if (card.helper != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(card.helper!, style: Theme.of(context).textTheme.labelLarge),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(card.body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

final class _VisualizationSurface extends StatelessWidget {
  const _VisualizationSurface({required this.child, required this.severity});

  final Widget child;
  final VisualizationSeverity severity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: AppElevation.sm,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.68),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(
          color: _severityColor(scheme, severity).withValues(
            alpha: severity == VisualizationSeverity.neutral ? 0.18 : 0.36,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    );
  }
}

final class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.icon,
    required this.title,
    required this.severity,
  });

  final IconData icon;
  final String title;
  final VisualizationSeverity severity;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _severityColor(
              Theme.of(context).colorScheme,
              severity,
            ).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: AppIconSizes.md),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(width: AppSpacing.sm),
        SeverityBadge(severity: severity),
      ],
    );
  }
}

Color _severityColor(ColorScheme scheme, VisualizationSeverity severity) {
  return switch (severity) {
    VisualizationSeverity.success => AppColors.success,
    VisualizationSeverity.stable => scheme.primary,
    VisualizationSeverity.caution => AppColors.warning,
    VisualizationSeverity.warning => scheme.tertiary,
    VisualizationSeverity.critical => scheme.error,
    VisualizationSeverity.neutral => scheme.onSurfaceVariant,
  };
}

String _severityLabel(VisualizationSeverity severity) {
  return switch (severity) {
    VisualizationSeverity.success => 'Strong',
    VisualizationSeverity.stable => 'Stable',
    VisualizationSeverity.caution => 'Caution',
    VisualizationSeverity.warning => 'Warning',
    VisualizationSeverity.critical => 'Critical',
    VisualizationSeverity.neutral => 'Neutral',
  };
}
