import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/enums/database_enums.dart';
import '../../../../core/database/models/ritual_task_model.dart';
import '../../../../core/planning/planning.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/execution_dashboard_controller.dart';

final class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

final class MissionCard extends StatelessWidget {
  const MissionCard({
    required this.mission,
    this.journey,
    this.hero = false,
    super.key,
  });

  final MissionInstance mission;
  final JourneyState? journey;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final journeyState = journey;
    return _SurfaceCard(
      highlighted: hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const _IconBadge(icon: Icons.flag_outlined),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Today\'s Mission',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      mission.title,
                      style: hero
                          ? Theme.of(context).textTheme.headlineSmall
                          : Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              StatusChip(
                label: _label(mission.priority.name),
                tone: _priorityTone(mission.priority.name),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            mission.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (journeyState != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                StatusChip(
                  label: journeyState.currentPhase.title,
                  icon: Icons.layers_outlined,
                  tone: StatusTone.information,
                ),
                StatusChip(
                  label: 'Journey day ${journeyState.currentDayNumber}',
                  icon: Icons.route_outlined,
                ),
                StatusChip(
                  label:
                      'Expected ${_formatDate(journeyState.journeyStartDate.add(const Duration(days: 364)))}',
                  icon: Icons.event_available_outlined,
                ),
              ],
            ),
          ] else ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                StatusChip(
                  label: mission.focusArea,
                  icon: Icons.center_focus_strong_outlined,
                  tone: StatusTone.information,
                ),
                for (final habit in mission.recommendedHabits)
                  StatusChip(
                    label: _habitLabel(habit),
                    icon: Icons.check_circle_outline,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

final class RoutineCard extends StatelessWidget {
  const RoutineCard({required this.routine, super.key});

  final RoutineDashboardItem routine;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _IconBadge(
                icon: _routineIcon(routine.identifier),
                muted: !routine.active,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  routine.title,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            routine.description,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              StatusChip(label: routine.window),
              Text(
                routine.active
                    ? '${routine.taskCount} tasks'
                    : 'Not scheduled today',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: routine.active
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.onToggleComplete,
    required this.onStatusSelected,
    this.compact = false,
    super.key,
  });

  final RitualTaskModel task;
  final ValueChanged<bool> onToggleComplete;
  final ValueChanged<TaskStatus> onStatusSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final completed = task.status == TaskStatus.completed;
    return AnimatedContainer(
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      child: _SurfaceCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Checkbox(
              key: ValueKey<String>('task-toggle-${task.id}'),
              value: completed,
              onChanged: (value) => onToggleComplete(value ?? false),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                decoration: completed
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                        ),
                      ),
                      StatusChip(label: _taskStatusLabel(task.status)),
                    ],
                  ),
                  if (!compact && task.description != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      task.description!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  SizedBox(height: compact ? AppSpacing.xs : AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      if (!compact)
                        StatusChip(
                          label: _label(task.category.name),
                          icon: Icons.category_outlined,
                        ),
                      StatusChip(
                        label: _label(task.priority.name),
                        icon: Icons.priority_high_outlined,
                        tone: _priorityTone(task.priority.name),
                      ),
                      if (!compact && task.targetValue != null)
                        StatusChip(
                          label:
                              'Target ${_formatNumber(task.targetValue!)} ${task.targetUnit ?? ''}'
                                  .trim(),
                          icon: Icons.track_changes_outlined,
                        ),
                      if (!compact)
                        StatusChip(
                          label: task.completedAt == null
                              ? 'Completion pending'
                              : 'Completed ${_formatTimestamp(task.completedAt!)}',
                          icon: Icons.schedule_outlined,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<TaskStatus>(
              key: ValueKey<String>('task-menu-${task.id}'),
              tooltip: 'Change status',
              icon: const Icon(Icons.more_horiz),
              onSelected: onStatusSelected,
              itemBuilder: (context) => const <PopupMenuEntry<TaskStatus>>[
                PopupMenuItem<TaskStatus>(
                  value: TaskStatus.pending,
                  child: Text('Pending'),
                ),
                PopupMenuItem<TaskStatus>(
                  value: TaskStatus.completed,
                  child: Text('Complete'),
                ),
                PopupMenuItem<TaskStatus>(
                  value: TaskStatus.skipped,
                  child: Text('Skip'),
                ),
                PopupMenuItem<TaskStatus>(
                  value: TaskStatus.postponed,
                  child: Text('Postpone'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class ProgressCard extends StatelessWidget {
  const ProgressCard({
    required this.title,
    required this.value,
    required this.label,
    this.icon = Icons.trending_up_outlined,
    super.key,
  });

  final String title;
  final double value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0, 1).toDouble();
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _IconBadge(icon: icon),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '${(clamped * 100).round()}%',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(value: clamped, minHeight: 9),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

final class JourneyCard extends StatelessWidget {
  const JourneyCard({required this.state, super.key});

  final ExecutionDashboardState state;

  @override
  Widget build(BuildContext context) {
    final journey = state.plan.journeyState;
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Journey Overview',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          _InfoRow(
            label: 'Journey start',
            value: _formatDate(journey.journeyStartDate),
          ),
          _InfoRow(
            label: 'Current day',
            value: journey.currentDayNumber.toString(),
          ),
          _InfoRow(label: 'Current phase', value: journey.currentPhase.title),
          _InfoRow(
            label: 'Days completed',
            value: journey.daysCompleted.toString(),
          ),
          _InfoRow(
            label: 'Days remaining',
            value: journey.daysRemaining.toString(),
          ),
          const Divider(height: AppSpacing.lg),
          Text(
            journey.currentPhase.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final goal in journey.currentPhase.goals)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.check_circle_outline, size: AppIconSizes.sm),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(goal)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

enum StatusTone { neutral, success, warning, risk, information }

final class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.label,
    this.icon,
    this.tone = StatusTone.neutral,
    super.key,
  });

  final String label;
  final IconData? icon;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = _statusToneColor(scheme, tone);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: AppIconSizes.sm, color: accent),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: accent),
          ),
        ],
      ),
    );
  }
}

final class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    required this.title,
    required this.message,
    super.key,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: _SurfaceCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.inbox_outlined, size: AppIconSizes.lg),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: _SurfaceCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.error_outline, size: AppIconSizes.lg),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Something needs attention',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: 'Loading content',
      liveRegion: true,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _SkeletonBar(widthFactor: 0.42, height: 28, color: color),
              const SizedBox(height: AppSpacing.md),
              for (var index = 0; index < 3; index++) ...<Widget>[
                _SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _SkeletonBar(widthFactor: 0.64, height: 18, color: color),
                      const SizedBox(height: AppSpacing.md),
                      _SkeletonBar(widthFactor: 1, height: 12, color: color),
                      const SizedBox(height: AppSpacing.sm),
                      _SkeletonBar(widthFactor: 0.78, height: 12, color: color),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.widthFactor,
    required this.height,
    required this.color,
  });

  final double widthFactor;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}

final class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, this.highlighted = false});

  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: highlighted ? AppElevation.md : AppElevation.none,
      margin: EdgeInsets.zero,
      color: highlighted
          ? scheme.secondaryContainer.withValues(alpha: 0.42)
          : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          highlighted ? AppRadius.lg : AppRadius.md,
        ),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    );
  }
}

final class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, this.muted = false});

  final IconData icon;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: muted
            ? scheme.surfaceContainerHighest
            : scheme.primaryContainer.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, size: AppIconSizes.md),
    );
  }
}

final class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(value, style: Theme.of(context).textTheme.labelLarge),
        ],
      ),
    );
  }
}

IconData _routineIcon(String identifier) {
  return switch (identifier) {
    'morning_routine' => Icons.wb_sunny_outlined,
    'office_routine' => Icons.work_outline,
    'evening_routine' => Icons.nights_stay_outlined,
    'recovery_routine' => Icons.spa_outlined,
    'weekend_routine' => Icons.weekend_outlined,
    _ => Icons.task_alt_outlined,
  };
}

String _taskStatusLabel(TaskStatus status) {
  return switch (status) {
    TaskStatus.pending => 'Pending',
    TaskStatus.completed => 'Completed',
    TaskStatus.skipped => 'Skipped',
    TaskStatus.postponed => 'Postponed',
  };
}

String _label(String value) {
  if (value.isEmpty) {
    return value;
  }
  final spaced = value.replaceAll('_', ' ');
  return '${spaced[0].toUpperCase()}${spaced.substring(1)}';
}

String _habitLabel(String value) {
  return value
      .split('_')
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join(' ');
}

String _formatNumber(double value) {
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}

String _formatTimestamp(String value) {
  return DateFormat('HH:mm').format(DateTime.parse(value).toLocal());
}

String _formatDate(DateTime value) {
  return DateFormat('MMM d, yyyy').format(value.toLocal());
}

StatusTone _priorityTone(String priority) {
  return switch (priority) {
    'critical' => StatusTone.risk,
    'high' => StatusTone.warning,
    _ => StatusTone.neutral,
  };
}

Color _statusToneColor(ColorScheme scheme, StatusTone tone) {
  return switch (tone) {
    StatusTone.neutral => scheme.onSurfaceVariant,
    StatusTone.success => AppColors.success,
    StatusTone.warning => AppColors.warning,
    StatusTone.risk => AppColors.danger,
    StatusTone.information => AppColors.information,
  };
}
