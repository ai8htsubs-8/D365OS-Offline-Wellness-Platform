import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/recovery/recovery.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/visualization/visualization.dart';
import '../widgets/dashboard_widgets.dart';

final class RecoveryPage extends ConsumerWidget {
  const RecoveryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recoveryDashboardProvider);
    final visualization = ref.watch(visualizationEngineServiceProvider);
    return state.when(
      data: (dashboard) => _RecoveryScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: _scoreSection(dashboard.snapshot, visualization),
          ),
          SliverToBoxAdapter(
            child: _readinessSection(dashboard, visualization),
          ),
          SliverToBoxAdapter(child: _factorsSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _warningsSection(dashboard.snapshot)),
          SliverToBoxAdapter(
            child: _recommendationsSection(dashboard.snapshot),
          ),
          SliverToBoxAdapter(child: _trendSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _nextActionSection(dashboard.snapshot)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
      loading: () => const LoadingWidget(),
      error: (error, stackTrace) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(recoveryDashboardProvider),
      ),
    );
  }
}

Widget _scoreSection(
  RecoverySnapshot snapshot,
  VisualizationEngineService visualization,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      SectionHeader(
        title: 'Recovery Score',
        trailing: StatusChip(
          label: snapshot.localDate,
          icon: Icons.calendar_today_outlined,
        ),
      ),
      _RecoveryGrid(
        children: <Widget>[
          ScoreGauge(
            gauge: visualization.scoreGauge(
              label: 'Recovery score',
              score: snapshot.score.overall,
              helper: _statusLabel(snapshot.status),
            ),
            icon: Icons.spa_outlined,
          ),
          ProgressCard(
            title: 'Consistency',
            value: snapshot.score.consistency / 100,
            label: 'Recent recovery stability.',
            icon: Icons.repeat_outlined,
          ),
          ProgressCard(
            title: 'Momentum',
            value: snapshot.score.momentum / 100,
            label: _trendLabel(snapshot.trend),
            icon: Icons.trending_up_outlined,
          ),
        ],
      ),
    ],
  );
}

Widget _readinessSection(
  RecoveryDashboardState dashboard,
  VisualizationEngineService visualization,
) {
  final snapshot = dashboard.snapshot;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const SectionHeader(title: 'Readiness'),
      _RecoveryGrid(
        children: <Widget>[
          ScoreGauge(
            gauge: visualization.scoreGauge(
              label: 'Readiness',
              score: snapshot.readiness.score,
              helper: snapshot.readiness.message,
            ),
            icon: Icons.health_and_safety_outlined,
          ),
          _MetricTile(
            title: 'Workout intensity',
            value: dashboard.guidance.shouldDowngradeWorkoutIntensity
                ? 'Downgrade'
                : 'Planned',
            helper: dashboard.guidance.message,
            icon: Icons.speed_outlined,
          ),
        ],
      ),
    ],
  );
}

Widget _factorsSection(RecoverySnapshot snapshot) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const SectionHeader(title: 'Recovery Factors'),
      _RecoveryGrid(
        children: <Widget>[
          for (final factor in snapshot.factors) _FactorTile(factor: factor),
        ],
      ),
    ],
  );
}

Widget _warningsSection(RecoverySnapshot snapshot) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const SectionHeader(title: 'Warnings'),
      if (snapshot.warnings.isEmpty)
        const EmptyStateWidget(
          title: 'No recovery warnings',
          message: 'Recovery signals are stable for this date.',
        )
      else
        _RecoveryGrid(
          children: <Widget>[
            for (final warning in snapshot.warnings)
              _MetricTile(
                title: warning.title,
                value: warning.message,
                helper: warning.source,
                icon: Icons.warning_amber_outlined,
              ),
          ],
        ),
    ],
  );
}

Widget _recommendationsSection(RecoverySnapshot snapshot) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const SectionHeader(title: 'Recommendations'),
      _RecoveryGrid(
        children: <Widget>[
          for (final item in snapshot.recommendations)
            _MetricTile(
              title: item.title,
              value: item.message,
              helper: 'Priority ${item.priority + 1}',
              icon: Icons.tips_and_updates_outlined,
            ),
        ],
      ),
    ],
  );
}

Widget _trendSection(RecoverySnapshot snapshot) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const SectionHeader(title: 'Recovery Trend'),
      _MetricTile(
        title: _trendLabel(snapshot.trend),
        value: _score(snapshot.score.momentum),
        helper: 'Text-only trend from recent recovery snapshots.',
        icon: Icons.timeline_outlined,
      ),
    ],
  );
}

Widget _nextActionSection(RecoverySnapshot snapshot) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const SectionHeader(title: 'Next Recovery Action'),
      _MetricTile(
        title: 'Next action',
        value: snapshot.nextRecoveryAction,
        helper: _statusLabel(snapshot.category),
        icon: Icons.flag_outlined,
      ),
    ],
  );
}

final class _RecoveryScrollView extends StatelessWidget {
  const _RecoveryScrollView({required this.slivers});

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey<String>('recovery-page'),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverConstrainedCrossAxis(
            maxExtent: 980,
            sliver: SliverMainAxisGroup(slivers: slivers),
          ),
        ),
      ],
    );
  }
}

final class _RecoveryGrid extends StatelessWidget {
  const _RecoveryGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760
            ? 3
            : constraints.maxWidth >= 520
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - ((columns - 1) * AppSpacing.sm)) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

final class _FactorTile extends StatelessWidget {
  const _FactorTile({required this.factor});

  final RecoveryFactor factor;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _TileHeader(icon: _factorIcon(factor.type), title: factor.label),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _score(factor.score),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: (factor.score / 100).clamp(0, 1),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(factor.message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

final class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.helper,
    required this.icon,
  });

  final String title;
  final String value;
  final String helper;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _TileHeader(icon: icon, title: title),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(helper, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

final class _TileHeader extends StatelessWidget {
  const _TileHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: AppIconSizes.md),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
      ],
    );
  }
}

final class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: AppElevation.sm,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.68),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    );
  }
}

IconData _factorIcon(RecoveryFactorType type) {
  return switch (type) {
    RecoveryFactorType.sleep => Icons.bedtime_outlined,
    RecoveryFactorType.hydration => Icons.water_drop_outlined,
    RecoveryFactorType.workoutCompletion => Icons.fitness_center_outlined,
    RecoveryFactorType.workoutIntensity => Icons.speed_outlined,
    RecoveryFactorType.nutrition => Icons.restaurant_menu_outlined,
    RecoveryFactorType.smoking => Icons.smoke_free_outlined,
    RecoveryFactorType.currentStreak => Icons.local_fire_department_outlined,
    RecoveryFactorType.discipline => Icons.task_alt_outlined,
    RecoveryFactorType.recoveryRoutine => Icons.self_improvement_outlined,
    RecoveryFactorType.appearance => Icons.face_outlined,
  };
}

String _score(double value) => '${value.round()}%';

String _trendLabel(RecoveryTrend trend) {
  return switch (trend) {
    RecoveryTrend.rising => 'Rising',
    RecoveryTrend.steady => 'Steady',
    RecoveryTrend.falling => 'Falling',
  };
}

String _statusLabel(RecoveryStatus status) {
  return switch (status) {
    RecoveryStatus.excellent => 'Excellent',
    RecoveryStatus.good => 'Good',
    RecoveryStatus.moderate => 'Moderate',
    RecoveryStatus.poor => 'Poor',
    RecoveryStatus.critical => 'Critical',
  };
}
