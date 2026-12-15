import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/dependency_providers.dart';
import '../../../../core/database/enums/database_enums.dart';
import '../../../../core/database/models/ritual_task_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/spatial_glass_theme.dart';
import '../../application/execution_dashboard_controller.dart';
import '../widgets/ivory_executive_widgets.dart';

/// Production Home presentation for the Spatial Glass UI.

final class SpatialGlassHomePage extends ConsumerWidget {
  const SpatialGlassHomePage({
    required this.onViewPlan,
    this.reducedTransparency = false,
    super.key,
  });

  final VoidCallback onViewPlan;
  final bool reducedTransparency;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    SpatialGlassInstrumentation.markProviderRebuild();
    if (!ref.read(appSetupRepositoryProvider).isSessionAuthenticated) {
      return const Scaffold(
        body: Center(child: Text('Authenticate to view Home.')),
      );
    }
    final preferredName = ref
        .watch(userProfileProvider)
        .valueOrNull
        ?.preferredName;
    return ref
        .watch(executionDashboardProvider)
        .when(
          data: (state) => _SpatialHomeContent(
            state: state,
            preferredName: preferredName,
            reducedTransparency: reducedTransparency,
            onViewPlan: onViewPlan,
            onStatus: (task, status) => _updateTaskStatus(ref, task, status),
          ),
          loading: () {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          },
          error: (error, stackTrace) {
            return Scaffold(
              body: Center(child: Text('Unable to load Home: $error')),
            );
          },
        );
  }

  static Future<void> _updateTaskStatus(
    WidgetRef ref,
    RitualTaskModel task,
    TaskStatus status,
  ) async {
    final controller = ref.read(executionDashboardControllerProvider);
    await controller.updateTaskStatus(
      task: task,
      status: status,
      now: ref.read(executionDashboardClockProvider)(),
    );
    ref.invalidate(executionDashboardProvider);
  }
}

final class _SpatialHomeContent extends StatelessWidget {
  const _SpatialHomeContent({
    required this.state,
    required this.preferredName,
    required this.reducedTransparency,
    required this.onViewPlan,
    required this.onStatus,
  });
  final ExecutionDashboardState state;
  final String? preferredName;
  final bool reducedTransparency;
  final VoidCallback onViewPlan;
  final Future<void> Function(RitualTaskModel, TaskStatus) onStatus;
  @override
  Widget build(BuildContext context) {
    SpatialGlassInstrumentation.reset();
    SpatialGlassInstrumentation.markBuild();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base =
        Theme.of(context).extension<SpatialGlassThemeExtension>()?.tokens ??
        (dark ? SpatialGlassTokens.dark : SpatialGlassTokens.light);
    final tokens = reducedTransparency
        ? base.copyWith(reducedTransparency: true)
        : base;
    final commitments = _selectCommitments(state.tasks);
    final actionTask = _resolveActionTask(state, commitments);
    final warning = state.progress.warnings.isEmpty
        ? null
        : state.progress.warnings.first;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final scrollClearance = 96 + bottomInset + 24;
    return Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(color: tokens.ambientBackground),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFF163D35),
                Color(0xFF102E29),
                Color(0xFF0B201C),
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              key: const PageStorageKey<String>('spatial-glass-home'),
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, 16, 16, scrollClearance),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      RepaintBoundary(
                        child: _CommandPlane(
                          state: state,
                          preferredName: preferredName,
                          onViewPlan: onViewPlan,
                          tokens: tokens,
                          reducedTransparency: reducedTransparency,
                        ),
                      ),
                      const SizedBox(height: 12),
                      RepaintBoundary(
                        child: _DoThisNowPlane(
                          task: actionTask,
                          tokens: tokens,
                          reducedTransparency: reducedTransparency,
                          onComplete: actionTask == null
                              ? null
                              : () =>
                                    onStatus(actionTask, TaskStatus.completed),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _CommitmentDeck(
                        tasks: commitments,
                        tokens: tokens,
                        onStatus: onStatus,
                        reducedTransparency: reducedTransparency,
                      ),
                      const SizedBox(height: 12),
                      _AttentionChannel(
                        warning: warning,
                        tokens: tokens,
                        onAction: warning == null ? null : onViewPlan,
                      ),
                      const SizedBox(height: 12),
                      _DailyStatusInset(
                        completed: state.summary.completed,
                        total: state.summary.total,
                        tokens: tokens,
                        onViewPlan: onViewPlan,
                        reducedTransparency: reducedTransparency,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static List<RitualTaskModel> _selectCommitments(List<RitualTaskModel> tasks) {
    final pending =
        tasks.where((task) => task.status == TaskStatus.pending).toList()
          ..sort((left, right) {
            final priority = right.priority.index.compareTo(
              left.priority.index,
            );
            if (priority != 0) return priority;
            return (left.scheduledTime ?? '99:99').compareTo(
              right.scheduledTime ?? '99:99',
            );
          });
    return pending.take(3).toList(growable: false);
  }

  static RitualTaskModel? _resolveActionTask(
    ExecutionDashboardState state,
    List<RitualTaskModel> commitments,
  ) {
    final nextTitle =
        state.progress.transformationSnapshot?.nextBestAction.title;
    if (nextTitle != null) {
      final normalized = nextTitle.toLowerCase();
      for (final task in state.tasks) {
        if (task.status == TaskStatus.pending &&
            (task.title.toLowerCase().contains(normalized) ||
                normalized.contains(task.title.toLowerCase()))) {
          return task;
        }
      }
    }
    return commitments.isEmpty ? null : commitments.first;
  }
}

final class _CommandPlane extends StatelessWidget {
  const _CommandPlane({
    required this.state,
    required this.preferredName,
    required this.onViewPlan,
    required this.tokens,
    required this.reducedTransparency,
  });
  final ExecutionDashboardState state;
  final String? preferredName;
  final VoidCallback onViewPlan;
  final SpatialGlassTokens tokens;
  final bool reducedTransparency;
  @override
  Widget build(BuildContext context) {
    final journey = state.plan.journeyState;
    final localTime = state.now.toLocal();
    final baseGreeting = switch (localTime.hour) {
      < 12 => 'Good morning',
      < 17 => 'Good afternoon',
      _ => 'Good evening',
    };
    final name = preferredName?.trim();
    final greeting = name == null || name.isEmpty
        ? baseGreeting
        : '$baseGreeting, $name';
    final text = Theme.of(context).textTheme;
    final watermark = MediaQuery.textScalerOf(context).scale(1) < 1.3;
    return Semantics(
      container: true,
      label: 'D365OS command header. $greeting. Private and offline.',
      child: SpatialGlassSurface(
        tokens: tokens,
        kind: SpatialGlassSurfaceKind.command,
        depth: 1,
        useBlur: true,
        reducedTransparency: reducedTransparency,
        borderRadius: 28,
        child: Stack(
          children: <Widget>[
            Positioned(
              top: 6,
              right: 6,
              child: IconButton(
                tooltip: 'Open full plan',
                onPressed: onViewPlan,
                icon: Icon(
                  Icons.chevron_right,
                  color: tokens.commandGlassPrimaryText,
                ),
              ),
            ),
            if (watermark)
              Positioned(
                right: -64,
                top: -54,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.025,
                    child: ExcludeSemantics(
                      child: D365Logo(
                        variant: D365LogoVariant.ivory,
                        size: 220,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const D365BrandLockup(logoSize: 30),
                  const SizedBox(height: 4),
                  const PrivateOfflineBadge(),
                  const SizedBox(height: 16),
                  Text(
                    greeting,
                    style: text.headlineSmall?.copyWith(
                      fontFamily: AppTypography.displayFamily,
                      color: tokens.commandGlassPrimaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_dateLabel(localTime)}  ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¾Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢  Day ${journey.currentDayNumber.toString().padLeft(3, '0')}  ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¾Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€šÃ‚Â¦ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬ÃƒÂ¢Ã¢â‚¬Å¾Ã‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¦ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã¢â‚¬Â ÃƒÂ¢Ã¢â€šÂ¬Ã¢â€žÂ¢ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡Ãƒâ€šÃ‚Â¬ÃƒÆ’Ã¢â‚¬Â¦Ãƒâ€šÃ‚Â¡ÃƒÆ’Ã†â€™Ãƒâ€ Ã¢â‚¬â„¢ÃƒÆ’Ã‚Â¢ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¬Ãƒâ€¦Ã‚Â¡ÃƒÆ’Ã†â€™ÃƒÂ¢Ã¢â€šÂ¬Ã…Â¡ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¢  ${journey.currentPhase.title}',
                    style: text.bodySmall?.copyWith(
                      color: tokens.commandGlassSecondaryText,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "TODAY'S MISSION",
                    style: text.labelMedium?.copyWith(
                      color: tokens.commandGlassAccent,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.plan.mission.title,
                    style: text.headlineMedium?.copyWith(
                      color: tokens.commandGlassPrimaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.plan.mission.description,
                    style: text.bodyMedium?.copyWith(
                      color: tokens.commandGlassSecondaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Chip(
                    label: Text(_label(state.plan.mission.priority.name)),
                    labelStyle: text.labelMedium?.copyWith(
                      color: tokens.commandGlassAccent,
                    ),
                    side: BorderSide(color: tokens.commandGlassAccent),
                    backgroundColor: Colors.transparent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _DoThisNowPlane extends StatelessWidget {
  const _DoThisNowPlane({
    required this.task,
    required this.tokens,
    required this.reducedTransparency,
    required this.onComplete,
  });
  final RitualTaskModel? task;
  final SpatialGlassTokens tokens;
  final bool reducedTransparency;
  final VoidCallback? onComplete;
  @override
  Widget build(BuildContext context) {
    final metadata = task == null
        ? 'Your essential actions are clear for today.'
        : _taskMetadata(task!);
    return Semantics(
      container: true,
      label: task == null
          ? 'Do this now. No pending action.'
          : 'Do this now. ${task!.title}. $metadata',
      child: SpatialGlassSurface(
        tokens: tokens,
        kind: SpatialGlassSurfaceKind.action,
        depth: 3,
        useBlur: true,
        reducedTransparency: reducedTransparency,
        borderRadius: 24,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final largeText =
                  MediaQuery.textScalerOf(context).scale(1) >= 1.45;
              final stacked = largeText || constraints.maxWidth < 560;
              final details = Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'DO THIS NOW',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: tokens.actionGlassAccent,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      task?.title ?? 'All clear',
                      softWrap: true,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tokens.actionGlassPrimaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metadata,
                      softWrap: true,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: tokens.actionGlassSecondaryText,
                      ),
                    ),
                  ],
                ),
              );
              final leading = Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tokens.actionGlassIcon.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_taskIcon(task), color: tokens.actionGlassIcon),
              );
              final button = FilledButton.icon(
                onPressed: onComplete,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Complete', softWrap: false),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  backgroundColor: tokens.actionGlassAccent,
                  foregroundColor: tokens.commandGlassPrimaryText,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              );
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        leading,
                        const SizedBox(width: 14),
                        details,
                      ],
                    ),
                    const SizedBox(height: 14),
                    Align(alignment: Alignment.centerRight, child: button),
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  leading,
                  const SizedBox(width: 14),
                  details,
                  const SizedBox(width: 12),
                  button,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _CommitmentDeck extends StatelessWidget {
  const _CommitmentDeck({
    required this.tasks,
    required this.tokens,
    required this.onStatus,
    required this.reducedTransparency,
  });
  final List<RitualTaskModel> tasks;
  final SpatialGlassTokens tokens;
  final Future<void> Function(RitualTaskModel, TaskStatus) onStatus;
  final bool reducedTransparency;

  @override
  Widget build(BuildContext context) => SpatialGlassSurface(
    tokens: tokens,
    kind: SpatialGlassSurfaceKind.information,
    depth: 1,
    reducedTransparency: reducedTransparency,
    borderRadius: 24,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "TODAY'S COMMITMENTS",
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: tokens.informationGlassPrimaryText,
              fontFamily: AppTypography.displayFamily,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${tasks.length} ESSENTIAL ${tasks.length == 1 ? 'ACTION' : 'ACTIONS'}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: tokens.informationGlassSecondaryText,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'All essential actions are clear for today.',
                style: TextStyle(color: tokens.informationGlassPrimaryText),
              ),
            )
          else
            for (var index = 0; index < tasks.length; index++) ...<Widget>[
              if (index > 0)
                Divider(
                  color: tokens.informationGlassSecondaryText.withValues(
                    alpha: 0.2,
                  ),
                  height: 1,
                ),
              _SpatialCommitmentRow(
                index: index + 1,
                task: tasks[index],
                tokens: tokens,
                onStatus: (status) => onStatus(tasks[index], status),
              ),
            ],
        ],
      ),
    ),
  );
}

final class _SpatialCommitmentRow extends StatefulWidget {
  const _SpatialCommitmentRow({
    required this.index,
    required this.task,
    required this.tokens,
    required this.onStatus,
  });
  final int index;
  final RitualTaskModel task;
  final SpatialGlassTokens tokens;
  final Future<void> Function(TaskStatus) onStatus;
  @override
  State<_SpatialCommitmentRow> createState() => _SpatialCommitmentRowState();
}

final class _SpatialCommitmentRowState extends State<_SpatialCommitmentRow> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final completed = widget.task.status == TaskStatus.completed;
    final target = widget.task.targetValue == null
        ? widget.task.scheduledTime
        : '${_formatTarget(widget.task.targetValue!)} ${widget.task.targetUnit ?? ''}'
              .trim();
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.4;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.task.title,
          softWrap: true,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: widget.tokens.informationGlassPrimaryText,
            decoration: completed ? TextDecoration.lineThrough : null,
          ),
        ),
        if (target != null && target.isNotEmpty)
          Text(
            target,
            softWrap: true,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: widget.tokens.informationGlassSecondaryText,
            ),
          ),
      ],
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          tooltip: completed ? 'Mark pending' : 'Mark complete',
          onPressed: () => widget.onStatus(
            completed ? TaskStatus.pending : TaskStatus.completed,
          ),
          icon: Icon(
            completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: completed
                ? widget.tokens.actionGlassAccent
                : widget.tokens.informationGlassIcon,
          ),
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        ),
        SizedBox(
          width: 48,
          height: 48,
          child: PopupMenuButton<TaskStatus>(
            tooltip: 'Change commitment status',
            onSelected: widget.onStatus,
            itemBuilder: (context) => <PopupMenuEntry<TaskStatus>>[
              for (final status in TaskStatus.values)
                PopupMenuItem(value: status, child: Text(_label(status.name))),
            ],
          ),
        ),
      ],
    );
    final content = largeText
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  SizedBox(width: 34, child: _sequence(context)),
                  const SizedBox(width: 10),
                  Expanded(child: title),
                ],
              ),
              Align(alignment: Alignment.centerRight, child: controls),
            ],
          )
        : Row(
            children: <Widget>[
              SizedBox(width: 34, child: _sequence(context)),
              const SizedBox(width: 10),
              Expanded(child: title),
              controls,
            ],
          );
    return Semantics(
      container: true,
      label: '${widget.task.title}, ${widget.task.status.name}',
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1,
        duration: duration,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _sequence(BuildContext context) => Text(
    widget.index.toString().padLeft(2, '0'),
    style: Theme.of(context).textTheme.labelLarge?.copyWith(
      color: widget.tokens.informationGlassAccent,
      fontFamily: AppTypography.displayFamily,
    ),
  );
}

final class _AttentionChannel extends StatelessWidget {
  const _AttentionChannel({
    required this.warning,
    required this.tokens,
    required this.onAction,
  });
  final String? warning;
  final SpatialGlassTokens tokens;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final hasWarning = warning != null;
    final message = warning ?? 'No active warnings.';
    return Semantics(
      container: true,
      label: '${hasWarning ? 'Attention' : 'All clear'}. $message',
      child: SpatialGlassSurface(
        tokens: tokens,
        kind: SpatialGlassSurfaceKind.attention,
        depth: 2,
        borderRadius: 16,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: <Widget>[
              Icon(
                hasWarning
                    ? Icons.warning_amber_outlined
                    : Icons.check_circle_outline,
                color: tokens.attentionGlassAccent,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  softWrap: true,
                  style: TextStyle(color: tokens.attentionGlassForeground),
                ),
              ),
              if (onAction != null)
                TextButton(onPressed: onAction, child: const Text('Review')),
            ],
          ),
        ),
      ),
    );
  }
}

final class _DailyStatusInset extends StatelessWidget {
  const _DailyStatusInset({
    required this.completed,
    required this.total,
    required this.tokens,
    required this.onViewPlan,
    required this.reducedTransparency,
  });
  final int completed;
  final int total;
  final SpatialGlassTokens tokens;
  final VoidCallback onViewPlan;
  final bool reducedTransparency;
  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >= 1.45 ||
        MediaQuery.sizeOf(context).width < 500;
    final heading = Text(
      "TODAY'S STATUS",
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: tokens.informationGlassPrimaryText,
        fontFamily: AppTypography.displayFamily,
      ),
    );
    final percent = Semantics(
      label: '${(progress * 100).round()} percent complete',
      child: Text(
        '${(progress * 100).round()}%',
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(color: tokens.informationGlassAccent),
      ),
    );
    return SpatialGlassSurface(
      tokens: tokens,
      kind: SpatialGlassSurfaceKind.information,
      depth: 1,
      inset: true,
      reducedTransparency: reducedTransparency,
      borderRadius: 24,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      heading,
                      const SizedBox(height: 4),
                      percent,
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[heading, percent],
                  ),
            const SizedBox(height: 10),
            Text(
              '$completed of $total tasks complete',
              style: TextStyle(color: tokens.informationGlassSecondaryText),
            ),
            const SizedBox(height: 10),
            Semantics(
              label:
                  '${(progress * 100).round()} percent of today\'s tasks complete',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: tokens.informationGlassSecondaryText
                      .withValues(alpha: 0.25),
                  color: tokens.informationGlassAccent,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (stacked)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onViewPlan,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('View full plan'),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: onViewPlan,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('View full plan'),
              ),
          ],
        ),
      ),
    );
  }
}

final class SpatialGlassNavigationBar extends StatelessWidget {
  const SpatialGlassNavigationBar({
    required this.tokens,
    required this.selectedIndex,
    required this.onDestinationSelected,
    super.key,
  });
  final SpatialGlassTokens tokens;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  @override
  Widget build(BuildContext context) {
    final items = <({String label, IconData icon})>[
      (label: 'Home', icon: Icons.home_outlined),
      (label: 'Plan', icon: Icons.checklist_outlined),
      (label: 'Health', icon: Icons.favorite_border),
      (label: 'Progress', icon: Icons.trending_up_outlined),
      (label: 'More', icon: Icons.grid_view_outlined),
    ];
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: SpatialGlassSurface(
        tokens: tokens,
        kind: SpatialGlassSurfaceKind.navigation,
        depth: 2,
        useBlur: true,
        reducedTransparency: tokens.reducedTransparency,
        borderRadius: 22,
        child: SizedBox(
          height: 70,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              children: <Widget>[
                for (var index = 0; index < items.length; index++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: index == selectedIndex,
                      label:
                          '${items[index].label}${index == selectedIndex ? ', selected' : ''}',
                      child: InkWell(
                        onTap: () => onDestinationSelected(index),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              items[index].icon,
                              color: index == selectedIndex
                                  ? tokens.navigationGlassSelected
                                  : tokens.navigationGlassUnselected,
                              size: 23,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              items[index].label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.visible,
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: index == selectedIndex
                                        ? tokens.navigationGlassPrimaryText
                                        : tokens.navigationGlassUnselected,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum SpatialGlassSurfaceKind {
  command,
  action,
  information,
  navigation,
  attention,
}

final class SpatialGlassSurface extends StatelessWidget {
  const SpatialGlassSurface({
    required this.tokens,
    required this.child,
    required this.depth,
    this.kind = SpatialGlassSurfaceKind.information,
    this.useBlur = false,
    this.reducedTransparency = false,
    this.inset = false,
    this.borderRadius = 20,
    super.key,
  });
  final SpatialGlassTokens tokens;
  final Widget child;
  final int depth;
  final SpatialGlassSurfaceKind kind;
  final bool useBlur;
  final bool reducedTransparency;
  final bool inset;
  final double borderRadius;
  @override
  Widget build(BuildContext context) {
    final fallback = reducedTransparency || tokens.reducedTransparency;
    final blur =
        useBlur && !fallback && SpatialGlassInstrumentation.markBlurLayer();
    final background = _background;
    final material = fallback ? background.withAlpha(255) : background;
    final surface = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: material,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: _border, width: inset ? 0.8 : 1),
          boxShadow: <BoxShadow>[
            if (!inset)
              BoxShadow(
                color: tokens.shadow,
                blurRadius: depth >= 3 ? 18 : 10,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: child,
      ),
    );
    if (!blur) return surface;
    final sigma = switch (kind) {
      SpatialGlassSurfaceKind.command => tokens.blurCommand,
      SpatialGlassSurfaceKind.action => tokens.blurAction,
      _ => tokens.blurShared,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: surface,
      ),
    );
  }

  Color get _background => switch (kind) {
    SpatialGlassSurfaceKind.command => tokens.commandGlassBackground,
    SpatialGlassSurfaceKind.action => tokens.actionGlassBackground,
    SpatialGlassSurfaceKind.information => tokens.informationGlassBackground,
    SpatialGlassSurfaceKind.navigation => tokens.navigationGlassBackground,
    SpatialGlassSurfaceKind.attention => tokens.attentionGlassBackground,
  };
  Color get _border => switch (kind) {
    SpatialGlassSurfaceKind.command => tokens.commandGlassBorder,
    SpatialGlassSurfaceKind.action => tokens.actionGlassBorder,
    SpatialGlassSurfaceKind.information => tokens.informationGlassBorder,
    SpatialGlassSurfaceKind.navigation => tokens.navigationGlassBorder,
    SpatialGlassSurfaceKind.attention => tokens.attentionGlassBorder,
  };
}

String _dateLabel(DateTime date) =>
    '${_weekday(date.weekday)}, ${_month(date.month)} ${date.day}';
String _weekday(int value) =>
    const <String>['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][value];
String _month(int value) => const <String>[
  '',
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
][value];
String _formatTarget(double value) => value == value.roundToDouble()
    ? value.round().toString()
    : value.toStringAsFixed(1);
String _taskMetadata(RitualTaskModel task) {
  final target = task.targetValue == null
      ? null
      : '${_formatTarget(task.targetValue!)} ${task.targetUnit ?? ''}'.trim();
  final values = <String>[
    if (target != null && target.isNotEmpty) target,
    if (task.scheduledTime != null && task.scheduledTime!.isNotEmpty)
      task.scheduledTime!,
  ];
  return values.isEmpty ? 'Essential action' : values.join(' / ');
}

IconData _taskIcon(RitualTaskModel? task) => switch (task?.category) {
  TaskCategory.water => Icons.water_drop_outlined,
  TaskCategory.movement => Icons.bolt_outlined,
  TaskCategory.sleep => Icons.nightlight_outlined,
  TaskCategory.nutrition => Icons.restaurant_outlined,
  TaskCategory.smoking => Icons.smoke_free_outlined,
  _ => Icons.check_circle_outline,
};
String _label(String value) {
  final spaced = value.replaceAllMapped(
    RegExp(r'([a-z])([A-Z])'),
    (match) => '${match[1]} ${match[2]}',
  );
  return spaced.isEmpty ? value : spaced[0].toUpperCase() + spaced.substring(1);
}
