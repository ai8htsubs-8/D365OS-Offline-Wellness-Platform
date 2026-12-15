import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/exercise/exercise.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/execution_dashboard_controller.dart';
import '../widgets/dashboard_widgets.dart';

final class WorkoutPage extends ConsumerStatefulWidget {
  const WorkoutPage({super.key});

  @override
  ConsumerState<WorkoutPage> createState() => _WorkoutPageState();
}

final class _WorkoutPageState extends ConsumerState<WorkoutPage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final plan = ref.watch(todaysWorkoutProvider);
    return plan.when(
      data: (workout) => _WorkoutScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Today\'s Workout',
              trailing: FilledButton.icon(
                onPressed: _busy ? null : _completeWorkout,
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline),
                label: const Text('Complete'),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _WorkoutHero(plan: workout)),
          const SliverToBoxAdapter(child: SectionHeader(title: 'Exercises')),
          SliverList.builder(
            itemCount: workout.exerciseGroups.length,
            itemBuilder: (context, index) =>
                _ExerciseGroupCard(group: workout.exerciseGroups[index]),
          ),
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Session History'),
          ),
          SliverToBoxAdapter(
            child: _SessionHistory(
              sessions: ref.watch(todaysWorkoutSessionsProvider),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
      loading: () => const LoadingWidget(),
      error: (error, stackTrace) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(todaysWorkoutProvider),
      ),
    );
  }

  Future<void> _completeWorkout() async {
    setState(() => _busy = true);
    try {
      final completed = await ref
          .read(workoutPageControllerProvider)
          .completeToday();
      ref.invalidate(todaysWorkoutProvider);
      ref.invalidate(todaysWorkoutSessionsProvider);
      ref.invalidate(executionDashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${completed.plan.title} completed: ${completed.summary.estimatedCalories.round()} kcal',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }
}

final class _WorkoutScrollView extends StatelessWidget {
  const _WorkoutScrollView({required this.slivers});

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey<String>('workout-page'),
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

final class _WorkoutHero extends StatelessWidget {
  const _WorkoutHero({required this.plan});

  final WorkoutPlan plan;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.fitness_center, size: AppIconSizes.lg),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        plan.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        plan.goal,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                StatusChip(
                  label: '${plan.estimatedDurationMinutes} min',
                  icon: Icons.timer_outlined,
                ),
                StatusChip(
                  label: '${plan.totalExercises} exercises',
                  icon: Icons.list_alt_outlined,
                ),
                StatusChip(
                  label: 'Level ${plan.difficultyLevel}',
                  icon: Icons.speed_outlined,
                ),
                StatusChip(
                  label: _recoveryLabel(plan.recoveryStatus),
                  icon: Icons.spa_outlined,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _ExerciseGroupCard extends StatelessWidget {
  const _ExerciseGroupCard({required this.group});

  final ExerciseGroup group;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: AppElevation.sm,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.68),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      group.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  StatusChip(label: _bodyPartLabel(group.primaryBodyPart)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final set in group.sets)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: _ExerciseRow(set: set),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.set});

  final ExerciseSet set;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Icon(Icons.radio_button_unchecked, size: AppIconSizes.sm),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                set.exercise.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  StatusChip(label: '${set.sets} sets'),
                  if (set.reps != null) StatusChip(label: '${set.reps} reps'),
                  if (set.durationSeconds != null)
                    StatusChip(
                      label: '${(set.durationSeconds! / 60).ceil()} min',
                    ),
                  StatusChip(label: '${set.restSeconds}s rest'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _SessionHistory extends StatelessWidget {
  const _SessionHistory({required this.sessions});

  final AsyncValue<List<WorkoutSession>> sessions;

  @override
  Widget build(BuildContext context) {
    return sessions.when(
      data: (items) {
        if (items.isEmpty) {
          return const EmptyStateWidget(
            title: 'No workout session logged today',
            message: 'Session history appears after completion.',
          );
        }
        return Column(
          children: <Widget>[
            for (final session in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _SessionCard(session: session),
              ),
          ],
        );
      },
      loading: () => const LoadingWidget(),
      error: (error, stackTrace) =>
          ErrorStateWidget(message: error.toString(), onRetry: () {}),
    );
  }
}

final class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});

  final WorkoutSession session;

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
      child: ListTile(
        leading: const Icon(Icons.check_circle_outline),
        title: Text(session.plan.title),
        subtitle: Text(
          '${session.summary.durationMinutes} min, ${session.summary.estimatedCalories.round()} kcal, ${session.summary.completedExercises}/${session.summary.totalExercises} exercises',
        ),
        trailing: StatusChip(label: _sessionLabel(session.status)),
      ),
    );
  }
}

String _bodyPartLabel(BodyPart part) {
  return switch (part) {
    BodyPart.chest => 'Chest',
    BodyPart.back => 'Back',
    BodyPart.shoulders => 'Shoulders',
    BodyPart.arms => 'Arms',
    BodyPart.legs => 'Legs',
    BodyPart.core => 'Core',
    BodyPart.cardio => 'Cardio',
    BodyPart.mobility => 'Mobility',
    BodyPart.recovery => 'Recovery',
  };
}

String _recoveryLabel(RecoveryStatus status) {
  return switch (status) {
    RecoveryStatus.ready => 'Ready',
    RecoveryStatus.light => 'Light',
    RecoveryStatus.recovery => 'Recovery',
  };
}

String _sessionLabel(WorkoutSessionStatus status) {
  return switch (status) {
    WorkoutSessionStatus.planned => 'Planned',
    WorkoutSessionStatus.active => 'Active',
    WorkoutSessionStatus.completed => 'Completed',
    WorkoutSessionStatus.skipped => 'Skipped',
  };
}
