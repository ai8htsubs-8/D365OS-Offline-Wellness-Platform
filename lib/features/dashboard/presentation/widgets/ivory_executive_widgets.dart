import 'package:flutter/material.dart';

import '../../../../core/database/enums/database_enums.dart';
import '../../../../core/database/models/ritual_task_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/execution_dashboard_controller.dart';

/// The approved D365OS mark, kept separate from navigation iconography.
final class D365Logo extends StatelessWidget {
  const D365Logo({
    this.variant = D365LogoVariant.ivory,
    this.size = 32,
    super.key,
  });

  final D365LogoVariant variant;
  final double size;

  String get _asset => switch (variant) {
    D365LogoVariant.silver => 'assets/branding/d365os_logo_silver.png',
    D365LogoVariant.ivory => 'assets/branding/d365os_logo_ivory.png',
    D365LogoVariant.forest => 'assets/branding/d365os_logo_forest.png',
    D365LogoVariant.alpha => 'assets/branding/d365os_logo_alpha.png',
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'D365OS logo',
      image: true,
      child: Image.asset(
        _asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

enum D365LogoVariant { silver, ivory, forest, alpha }

final class D365BrandLockup extends StatelessWidget {
  const D365BrandLockup({this.dark = true, this.logoSize = 32, super.key});

  final bool dark;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final color = dark ? IvoryColors.ivory : IvoryColors.deepForest;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        D365Logo(
          variant: dark ? D365LogoVariant.ivory : D365LogoVariant.forest,
          size: logoSize,
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            'D365OS',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontFamily: AppTypography.displayFamily,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }
}

final class PrivateOfflineBadge extends StatelessWidget {
  const PrivateOfflineBadge({this.dark = true, super.key});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? IvoryColors.mineralMist : IvoryColors.deepForest;
    return Semantics(
      label: 'Private and offline',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.lock_outline, size: AppIconSizes.sm, color: foreground),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              'Private · Offline',
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

final class D365CommandHeader extends StatelessWidget {
  const D365CommandHeader({
    required this.state,
    required this.onOpenPlan,
    this.preferredName,
    super.key,
  });

  final ExecutionDashboardState state;
  final VoidCallback onOpenPlan;
  final String? preferredName;

  @override
  Widget build(BuildContext context) {
    final journey = state.plan.journeyState;
    final localTime = state.now.toLocal();
    final greetingBase = switch (localTime.hour) {
      < 12 => 'Good morning',
      < 17 => 'Good afternoon',
      _ => 'Good evening',
    };
    final safeName = preferredName?.trim();
    final greeting = safeName == null || safeName.isEmpty
        ? greetingBase
        : '$greetingBase, $safeName';
    final day = journey.currentDayNumber.toString().padLeft(3, '0');
    final phase = journey.currentPhase.title;
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return Semantics(
      container: true,
      label: 'D365OS command header. $greeting. Day $day. $phase.',
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: IvoryColors.deepForest,
          borderRadius: BorderRadius.circular(IvoryRadius.major),
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 360 || textScale >= 1.3;
            final showWatermark = !compact && textScale <= 1.3;
            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                if (showWatermark)
                  Positioned(
                    right: -90,
                    top: 8,
                    child: Opacity(
                      opacity: 0.03,
                      child: ExcludeSemantics(
                        child: D365Logo(
                          variant: D365LogoVariant.ivory,
                          size: 240,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    onPressed: onOpenPlan,
                    tooltip: 'Open full plan',
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.chevron_right,
                      color: IvoryColors.ivory,
                      size: AppIconSizes.lg,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        D365BrandLockup(logoSize: 28),
                        SizedBox(height: AppSpacing.xs),
                        PrivateOfflineBadge(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      greeting,
                      style: textTheme.headlineSmall?.copyWith(
                        fontFamily: AppTypography.displayFamily,
                        fontWeight: FontWeight.w600,
                        color: IvoryColors.ivory,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    D365HeaderMetadata(
                      dateLabel: _dateLabel(localTime),
                      day: day,
                      phaseTitle: phase,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      "TODAY'S MISSION",
                      style: textTheme.labelMedium?.copyWith(
                        color: IvoryColors.champagneBronze,
                        letterSpacing: 1.1,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    LayoutBuilder(
                      builder: (context, missionConstraints) {
                        final missionCompact =
                            missionConstraints.maxWidth < 330 ||
                            textScale >= 1.3;
                        final copy = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              state.plan.mission.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.headlineMedium?.copyWith(
                                fontFamily: AppTypography.displayFamily,
                                fontWeight: FontWeight.w600,
                                color: IvoryColors.ivory,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              state.plan.mission.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                color: IvoryColors.mineralMist,
                                height: 1.1,
                              ),
                            ),
                          ],
                        );
                        if (missionCompact) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              copy,
                              const SizedBox(height: AppSpacing.sm),
                              PriorityChip(
                                priority: state.plan.mission.priority.name,
                              ),
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(child: copy),
                            const SizedBox(width: AppSpacing.md),
                            Container(
                              width: 1,
                              height: 58,
                              color: IvoryColors.mineralMist.withValues(
                                alpha: 0.18,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            PriorityChip(
                              priority: state.plan.mission.priority.name,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static String _dateLabel(DateTime date) {
    const weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }
}

final class D365HeaderMetadata extends StatelessWidget {
  const D365HeaderMetadata({
    required this.dateLabel,
    required this.day,
    required this.phaseTitle,
    super.key,
  });

  final String dateLabel;
  final String day;
  final String phaseTitle;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontFamily: AppTypography.bodyFamily,
      fontWeight: FontWeight.w500,
      color: IvoryColors.mineralMist,
      height: 1.2,
      letterSpacing: 0.1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '$dateLabel \u2022 Day $day',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(phaseTitle, softWrap: true, style: style),
      ],
    );
  }
}

final class PriorityChip extends StatelessWidget {
  const PriorityChip({required this.priority, super.key});

  final String priority;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: IvoryColors.champagneBronze.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(IvoryRadius.compact),
        border: Border.all(
          color: IvoryColors.champagneBronze.withValues(alpha: 0.55),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          '${priority.toUpperCase()} PRIORITY',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: IvoryColors.champagneBronze,
            letterSpacing: 0.7,
          ),
        ),
      ),
    );
  }
}

final class D365NextActionSurface extends StatelessWidget {
  const D365NextActionSurface({
    required this.title,
    required this.description,
    required this.onComplete,
    this.metadata,
    this.icon = Icons.bolt_outlined,
    super.key,
  });

  final String title;
  final String description;
  final String? metadata;
  final VoidCallback? onComplete;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'DO THIS NOW',
          style: textTheme.labelMedium?.copyWith(
            color: IvoryColors.emerald,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleLarge?.copyWith(
            fontFamily: AppTypography.displayFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (description.trim().isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium,
          ),
        ],
        if (metadata != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(metadata!, style: textTheme.labelMedium),
        ],
      ],
    );
    final action = IvoryPrimaryButton(
      label: onComplete == null ? 'Clear' : 'Complete',
      icon: onComplete == null ? Icons.check : Icons.arrow_forward,
      onPressed: onComplete,
    );
    return Semantics(
      container: true,
      label:
          'Do this now. $title.${onComplete == null ? '' : ' Mark complete.'}',
      child: IvorySurface(
        elevation: 2,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(1) >= 1.3;
            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _IvoryIconBadge(icon: icon),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: details),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(alignment: Alignment.centerRight, child: action),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _IvoryIconBadge(icon: icon),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: details),
                const SizedBox(width: AppSpacing.sm),
                action,
              ],
            );
          },
        ),
      ),
    );
  }
}

final class CommitmentsPanel extends StatelessWidget {
  const CommitmentsPanel({
    required this.tasks,
    required this.onStatus,
    super.key,
  });

  final List<RitualTaskModel> tasks;
  final Future<void> Function(RitualTaskModel task, TaskStatus status) onStatus;

  @override
  Widget build(BuildContext context) {
    final heading = Text(
      "TODAY'S COMMITMENTS",
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontFamily: AppTypography.displayFamily,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );
    final count = Text(
      '${tasks.length} ESSENTIAL ${tasks.length == 1 ? 'ACTION' : 'ACTIONS'}',
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: IvoryColors.graphite,
        letterSpacing: 0.5,
      ),
    );
    return IvorySurface(
      elevation: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < 390 ||
                  MediaQuery.textScalerOf(context).scale(1) >= 1.3;
              return compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        heading,
                        const SizedBox(height: AppSpacing.xs),
                        count,
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[heading, count],
                    );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          if (tasks.isEmpty)
            const Text('All essential actions are clear for today.')
          else
            for (var index = 0; index < tasks.length; index++) ...<Widget>[
              if (index > 0) const Divider(height: 1),
              CommitmentRow(
                index: index + 1,
                task: tasks[index],
                onStatus: (status) => onStatus(tasks[index], status),
              ),
            ],
        ],
      ),
    );
  }
}

final class CommitmentRow extends StatelessWidget {
  const CommitmentRow({
    required this.index,
    required this.task,
    required this.onStatus,
    super.key,
  });

  final int index;
  final RitualTaskModel task;
  final Future<void> Function(TaskStatus status) onStatus;

  @override
  Widget build(BuildContext context) {
    final completed = task.status == TaskStatus.completed;
    final target = task.targetValue == null
        ? task.scheduledTime
        : '${_formatTarget(task.targetValue!)} ${task.targetUnit ?? ''}'.trim();
    final controls = <Widget>[
      IconButton(
        tooltip: completed ? 'Mark pending' : 'Mark complete',
        onPressed: () =>
            onStatus(completed ? TaskStatus.pending : TaskStatus.completed),
        icon: Icon(
          completed ? Icons.check_circle : Icons.radio_button_unchecked,
          color: completed ? IvoryColors.emerald : IvoryColors.graphite,
        ),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        visualDensity: VisualDensity.compact,
      ),
      SizedBox(
        width: 36,
        height: 36,
        child: PopupMenuButton<TaskStatus>(
          tooltip: 'Change commitment status',
          onSelected: onStatus,
          padding: EdgeInsets.zero,
          iconSize: 20,
          itemBuilder: (context) => <PopupMenuEntry<TaskStatus>>[
            for (final status in TaskStatus.values)
              PopupMenuItem<TaskStatus>(
                value: status,
                child: Text(_statusLabel(status)),
              ),
          ],
        ),
      ),
    ];
    return Semantics(
      container: true,
      label: '${task.title}, ${task.status.name}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxWidth < 260 ||
              MediaQuery.textScalerOf(context).scale(1) >= 1.3;
          final number = SizedBox(
            width: 28,
            child: Text(
              index.toString().padLeft(2, '0'),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: IvoryColors.champagneBronze,
                fontFamily: AppTypography.displayFamily,
              ),
            ),
          );
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  decoration: completed ? TextDecoration.lineThrough : null,
                  color: completed ? IvoryColors.graphite : null,
                ),
              ),
              if (target != null && target.isNotEmpty)
                Text(target, style: Theme.of(context).textTheme.bodySmall),
              if (task.status != TaskStatus.pending)
                Text(
                  task.status.name.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: completed ? IvoryColors.emerald : IvoryColors.amber,
                  ),
                ),
            ],
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    number,
                    Expanded(child: details),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: controls,
                ),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              number,
              Expanded(child: details),
              ...controls,
            ],
          );
        },
      ),
    );
  }

  static String _formatTarget(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);

  static String _statusLabel(TaskStatus status) => switch (status) {
    TaskStatus.pending => 'Pending',
    TaskStatus.completed => 'Completed',
    TaskStatus.skipped => 'Skipped',
    TaskStatus.postponed => 'Postponed',
  };
}

final class AttentionStrip extends StatelessWidget {
  const AttentionStrip({
    required this.message,
    required this.onAction,
    super.key,
  });

  final String message;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Attention. $message',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: IvoryColors.amber.withValues(alpha: 0.10),
          border: const Border(
            left: BorderSide(color: IvoryColors.amber, width: 3),
          ),
          borderRadius: BorderRadius.circular(IvoryRadius.compact),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.warning_amber_outlined,
              color: IvoryColors.amber,
              size: AppIconSizes.md,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message, softWrap: true)),
            if (onAction != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                child: const Text('Review'),
              ),
          ],
        ),
      ),
    );
  }
}

final class DailyStatusSection extends StatelessWidget {
  const DailyStatusSection({
    required this.completed,
    required this.total,
    required this.onViewPlan,
    super.key,
  });

  final int completed;
  final int total;
  final VoidCallback onViewPlan;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
    return IvorySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < 340 ||
                  MediaQuery.textScalerOf(context).scale(1) >= 1.3;
              final heading = Text(
                "TODAY'S STATUS",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontFamily: AppTypography.displayFamily,
                  fontWeight: FontWeight.w600,
                ),
              );
              final percentage = Semantics(
                label: '${(progress * 100).round()} percent complete',
                child: Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontFamily: AppTypography.displayFamily,
                    color: IvoryColors.emerald,
                  ),
                ),
              );
              return compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[heading, percentage],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[heading, percentage],
                    );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('$completed of $total tasks complete'),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label:
                '${(progress * 100).round()} percent of today\'s tasks complete',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(IvoryRadius.compact),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: IvoryColors.mineralMist,
                color: IvoryColors.emerald,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: onViewPlan,
              icon: const Icon(Icons.arrow_forward, size: AppIconSizes.sm),
              label: const Text('View full plan'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class IvorySurface extends StatelessWidget {
  const IvorySurface({required this.child, this.elevation = 1, super.key});

  final Widget child;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: IvoryColors.raisedSurface,
      elevation: elevation,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(IvoryRadius.major),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(IvoryRadius.major),
          border: Border.all(color: IvoryColors.warmDivider),
        ),
        child: child,
      ),
    );
  }
}

final class IvoryPrimaryButton extends StatelessWidget {
  const IvoryPrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: AppIconSizes.sm),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: IvoryColors.emerald,
        foregroundColor: IvoryColors.ivory,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(IvoryRadius.compact),
        ),
      ),
    );
  }
}

final class _IvoryIconBadge extends StatelessWidget {
  const _IvoryIconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: IvoryColors.mineralMist,
        borderRadius: BorderRadius.circular(IvoryRadius.compact),
      ),
      child: Icon(icon, color: IvoryColors.deepForest),
    );
  }
}
