import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/database/enums/database_enums.dart';
import '../../../../core/database/models/ritual_task_model.dart';
import '../../../../core/insights/insights.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/spatial_glass_theme.dart';
import '../../../../core/visualization/visualization.dart';
import '../../application/execution_dashboard_controller.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/ivory_executive_widgets.dart';
import 'spatial_glass_home_page.dart';
import 'health_page.dart';
import 'more_page.dart';

final class ApplicationShellPage extends ConsumerStatefulWidget {
  const ApplicationShellPage({super.key});

  @override
  ConsumerState<ApplicationShellPage> createState() =>
      _ApplicationShellPageState();
}

final class _ApplicationShellPageState
    extends ConsumerState<ApplicationShellPage> {
  int _index = 0;

  static const List<_ShellDestination> _destinations = <_ShellDestination>[
    _ShellDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    _ShellDestination(
      label: 'Plan',
      icon: Icons.checklist_outlined,
      selectedIcon: Icons.checklist,
    ),
    _ShellDestination(
      label: 'Health',
      icon: Icons.favorite_border,
      selectedIcon: Icons.favorite,
    ),
    _ShellDestination(
      label: 'Progress',
      icon: Icons.trending_up_outlined,
      selectedIcon: Icons.trending_up,
    ),
    _ShellDestination(
      label: 'More',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final setupRepository = ref.read(appSetupRepositoryProvider);
    if (!setupRepository.isSessionAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoute.pinVerification.path);
      });
      return const Scaffold(body: Center(child: Text('Locked')));
    }

    final isHome = _index == 0;
    return Scaffold(
      appBar: isHome
          ? null
          : AppBar(
              title: Text(_destinations[_index].label),
              centerTitle: false,
            ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (isHome ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
              statusBarColor: isHome
                  ? IvoryColors.deepForest
                  : IvoryColors.canvas,
              systemNavigationBarColor: IvoryColors.deepForest,
            ),
        child: IndexedStack(
          index: _index,
          children: <Widget>[
            SpatialGlassHomePage(onViewPlan: () => _selectTab(1)),
            SafeArea(child: const _PlanPage()),
            SafeArea(child: const HealthPage()),
            SafeArea(child: const _ProgressPage()),
            SafeArea(child: const MorePage()),
          ],
        ),
      ),
      bottomNavigationBar: _index == 0
          ? SpatialGlassNavigationBar(
              tokens:
                  Theme.of(
                    context,
                  ).extension<SpatialGlassThemeExtension>()?.tokens ??
                  (Theme.of(context).brightness == Brightness.dark
                      ? SpatialGlassTokens.dark
                      : SpatialGlassTokens.light),
              selectedIndex: _index,
              onDestinationSelected: _selectTab,
            )
          : NavigationBar(
              selectedIndex: _index,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: _selectTab,
              destinations: <NavigationDestination>[
                for (final item in _destinations)
                  NavigationDestination(
                    icon: Icon(item.icon, size: AppIconSizes.md),
                    selectedIcon: Icon(
                      item.selectedIcon,
                      size: AppIconSizes.md,
                    ),
                    label: item.label,
                    tooltip: item.label,
                  ),
              ],
            ),
    );
  }

  void _selectTab(int value) {
    if (_index == value) return;
    setState(() => _index = value);
  }
}

final class _HomeDashboardPage extends ConsumerStatefulWidget {
  const _HomeDashboardPage({required this.onViewPlan});

  final VoidCallback onViewPlan;

  @override
  ConsumerState<_HomeDashboardPage> createState() => _HomeDashboardPageState();
}

final class _HomeDashboardPageState extends ConsumerState<_HomeDashboardPage> {
  @override
  Widget build(BuildContext context) {
    final preferredName = ref
        .watch(userProfileProvider)
        .valueOrNull
        ?.preferredName;
    return _DashboardAsyncView(
      builder: (state) => _buildDashboard(state, preferredName),
    );
  }

  Widget _buildDashboard(ExecutionDashboardState state, String? preferredName) {
    final commitments = _selectCommitments(state.tasks);
    final actionTask = _resolveActionTask(state, commitments);
    final transformation = state.progress.transformationSnapshot;
    final actionTitle =
        transformation?.nextBestAction.title ??
        actionTask?.title ??
        'Your essential actions are clear';
    final actionMetadata = actionTask == null
        ? null
        : _taskMetadata(actionTask);
    final warning = state.progress.warnings.isEmpty
        ? null
        : state.progress.warnings.first;
    final actionSurface = D365NextActionSurface(
      title: actionTitle,
      description: '',
      metadata: actionMetadata,
      onComplete: actionTask == null
          ? null
          : () => _updateTaskStatus(ref, actionTask, TaskStatus.completed),
    );

    return _DashboardScrollView(
      pageKey: 'home-dashboard',
      horizontalPadding: AppSpacing.lg,
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: D365CommandHeader(
            state: state,
            onOpenPlan: widget.onViewPlan,
            preferredName: preferredName,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: actionSurface,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: CommitmentsPanel(
              tasks: commitments,
              onStatus: (task, status) => _updateTaskStatus(ref, task, status),
            ),
          ),
        ),
        if (warning != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: AttentionStrip(
                message: warning,
                onAction: widget.onViewPlan,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: DailyStatusSection(
              completed: state.summary.completed,
              total: state.summary.total,
              onViewPlan: widget.onViewPlan,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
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
            final leftTime = left.scheduledTime ?? '99:99';
            final rightTime = right.scheduledTime ?? '99:99';
            return leftTime.compareTo(rightTime);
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

  static String? _taskMetadata(RitualTaskModel task) {
    final target = task.targetValue == null
        ? null
        : '${task.targetValue!.toStringAsFixed(task.targetValue == task.targetValue!.roundToDouble() ? 0 : 1)} ${task.targetUnit ?? ''}'
              .trim();
    final values = <String>[
      if (target != null && target.isNotEmpty) target,
      if (task.scheduledTime != null && task.scheduledTime!.isNotEmpty)
        task.scheduledTime!,
    ];
    return values.isEmpty ? null : values.join(' / ');
  }
}

final class _PlanPage extends ConsumerWidget {
  const _PlanPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _DashboardAsyncView(
      builder: (state) => _DashboardScrollView(
        pageKey: 'plan-page',
        slivers: <Widget>[
          SliverToBoxAdapter(child: JourneyCard(state: state)),
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Mission Details'),
          ),
          SliverToBoxAdapter(child: MissionCard(mission: state.plan.mission)),
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Execution Plan'),
          ),
          SliverToBoxAdapter(child: _PlanOverviewCard(state: state)),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Routine List',
              trailing: Text(
                '${state.routineCards.where((item) => item.active).length} active',
              ),
            ),
          ),
          SliverToBoxAdapter(child: _RoutineGrid(routines: state.routineCards)),
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Full Task List'),
          ),
          if (state.tasks.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyStateWidget(
                title: 'No tasks are scheduled today',
                message:
                    'Your full task list will appear after the Planning Engine creates today\'s plan.',
              ),
            )
          else
            SliverList.builder(
              itemCount: state.routineTaskGroups.length,
              itemBuilder: (context, index) =>
                  _RoutineTaskSection(group: state.routineTaskGroups[index]),
            ),
          SliverToBoxAdapter(child: _RecommendationPanel(state: state)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
    );
  }
}

final class _ProgressPage extends ConsumerWidget {
  const _ProgressPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _DashboardAsyncView(
      builder: (state) {
        final transformation = state.progress.transformationSnapshot;
        final visualization = ref.watch(visualizationEngineServiceProvider);
        final insightsState = ref.watch(insightsDashboardProvider);
        return _DashboardScrollView(
          pageKey: 'progress-page',
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Your progress signals',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push(AppRoute.reports.path),
                    icon: const Icon(Icons.summarize_outlined),
                    label: const Text('Reports'),
                  ),
                ],
              ),
            ),
            const SliverToBoxAdapter(
              child: SectionHeader(title: 'Core Scores'),
            ),
            SliverToBoxAdapter(
              child: _ResponsiveGrid(
                minChildWidth: 250,
                children: <Widget>[
                  ScoreGauge(
                    gauge: visualization.scoreGauge(
                      label: 'Transformation',
                      score: transformation?.overallTransformationScore ?? 0,
                      helper:
                          transformation?.riskLevel.message ??
                          'Waiting for today\'s transformation snapshot.',
                    ),
                    icon: Icons.auto_graph_outlined,
                  ),
                  ScoreGauge(
                    gauge: visualization.scoreGauge(
                      label: 'Discipline',
                      score: state.progress.disciplineScore ?? 0,
                      helper: 'Deterministic execution score for today.',
                    ),
                    icon: Icons.insights_outlined,
                  ),
                  ScoreGauge(
                    gauge: visualization.scoreGauge(
                      label: 'Recovery',
                      score: transformation?.recoveryScore ?? 0,
                      helper: 'Recovery contribution to today\'s readiness.',
                    ),
                    icon: Icons.spa_outlined,
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(child: _InsightsPanel(state: insightsState)),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          ],
        );
      },
    );
  }
}

final class _InsightsPanel extends StatelessWidget {
  const _InsightsPanel({required this.state});

  final AsyncValue<InsightsDashboardState> state;

  @override
  Widget build(BuildContext context) {
    return state.when(
      data: (dashboard) {
        final latestInsights = dashboard.latestInsights
            .map((item) => '${item.title}: ${item.message}')
            .join('\n');
        final recommendations = dashboard.topRecommendations
            .map((item) => '${item.title}: ${item.message}')
            .join('\n');
        final warnings = dashboard.warnings
            .map((item) => '${item.title}: ${item.message}')
            .join('\n');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SectionHeader(title: 'Insights'),
            _ResponsiveGrid(
              minChildWidth: 280,
              children: <Widget>[
                InsightTile(
                  card: VisualizationCard(
                    title: 'Latest insight',
                    body: latestInsights.isEmpty
                        ? 'No material pattern changes detected yet.'
                        : latestInsights,
                    severity: dashboard.latestInsights.isEmpty
                        ? VisualizationSeverity.neutral
                        : VisualizationSeverity.caution,
                  ),
                  icon: Icons.insights_outlined,
                ),
                TrendSummaryCard(
                  trend: VisualizationTrend(
                    label: 'Trend summary',
                    direction: dashboard.trendSummary.sevenDayTrend.name,
                    summary: dashboard.trendSummary.message,
                    severity: VisualizationSeverity.stable,
                  ),
                ),
                InsightTile(
                  card: VisualizationCard(
                    title: 'Recommended focus',
                    body: recommendations.isEmpty
                        ? 'No additional recommendations today.'
                        : recommendations,
                    severity: recommendations.isEmpty
                        ? VisualizationSeverity.success
                        : VisualizationSeverity.caution,
                  ),
                  icon: Icons.tips_and_updates_outlined,
                ),
                InsightTile(
                  card: VisualizationCard(
                    title: 'Attention',
                    body: warnings.isEmpty ? 'No active warnings.' : warnings,
                    severity: warnings.isEmpty
                        ? VisualizationSeverity.success
                        : VisualizationSeverity.warning,
                  ),
                  icon: Icons.warning_amber_outlined,
                ),
              ],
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

final class _DashboardAsyncView extends ConsumerWidget {
  const _DashboardAsyncView({required this.builder});

  final Widget Function(ExecutionDashboardState state) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(executionDashboardProvider);
    return state.when(
      data: builder,
      loading: () => const LoadingWidget(),
      error: (error, stackTrace) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(executionDashboardProvider),
      ),
    );
  }
}

final class _DashboardScrollView extends StatelessWidget {
  const _DashboardScrollView({
    required this.pageKey,
    required this.slivers,
    this.horizontalPadding = AppSpacing.md,
  });

  final String pageKey;
  final List<Widget> slivers;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: PageStorageKey<String>(pageKey),
      slivers: <Widget>[
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSpacing.md,
            horizontalPadding,
            AppSpacing.md,
          ),
          sliver: SliverConstrainedCrossAxis(
            maxExtent: 980,
            sliver: SliverMainAxisGroup(slivers: slivers),
          ),
        ),
      ],
    );
  }
}

final class _PlanOverviewCard extends StatelessWidget {
  const _PlanOverviewCard({required this.state});

  final ExecutionDashboardState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.md,
          children: <Widget>[
            _PlanStat(label: 'Total', value: state.summary.total.toString()),
            _PlanStat(
              label: 'Completed',
              value: state.summary.completed.toString(),
            ),
            _PlanStat(
              label: 'Pending',
              value: state.summary.pending.toString(),
            ),
            _PlanStat(
              label: 'Postponed',
              value: state.summary.postponed.toString(),
            ),
          ],
        ),
      ),
    );
  }
}

final class _PlanStat extends StatelessWidget {
  const _PlanStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

final class _RoutineGrid extends StatelessWidget {
  const _RoutineGrid({required this.routines});

  final List<RoutineDashboardItem> routines;

  @override
  Widget build(BuildContext context) {
    return _ResponsiveGrid(
      minChildWidth: 280,
      children: <Widget>[
        for (final routine in routines) RoutineCard(routine: routine),
      ],
    );
  }
}

final class _RoutineTaskSection extends ConsumerWidget {
  const _RoutineTaskSection({required this.group});

  final RoutineTaskGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (group.tasks.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeader(title: group.routine.title),
          for (final task in group.tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TaskCard(
                task: task,
                onToggleComplete: (value) => _updateTaskStatus(
                  ref,
                  task,
                  value ? TaskStatus.completed : TaskStatus.pending,
                ),
                onStatusSelected: (status) =>
                    _updateTaskStatus(ref, task, status),
              ),
            ),
        ],
      ),
    );
  }
}

final class _RecommendationPanel extends StatelessWidget {
  const _RecommendationPanel({required this.state});

  final ExecutionDashboardState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Plan Guidance'),
        if (state.plan.recommendations.isEmpty)
          const EmptyStateWidget(
            title: 'No additional guidance today',
            message: 'Your current plan already contains the required actions.',
          )
        else
          _ResponsiveGrid(
            minChildWidth: 280,
            children: <Widget>[
              for (final recommendation in state.plan.recommendations)
                InsightTile(
                  card: VisualizationCard(
                    title: recommendation.title,
                    body: recommendation.message,
                    severity: VisualizationSeverity.stable,
                  ),
                  icon: Icons.tips_and_updates_outlined,
                ),
            ],
          ),
      ],
    );
  }
}

final class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({required this.children, this.minChildWidth = 300});

  final List<Widget> children;
  final double minChildWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / minChildWidth).floor().clamp(
          1,
          3,
        );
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

Future<void> _updateTaskStatus(
  WidgetRef ref,
  RitualTaskModel task,
  TaskStatus status,
) async {
  final controller = ref.read(executionDashboardControllerProvider);
  final now = ref.read(executionDashboardClockProvider)();
  await controller.updateTaskStatus(task: task, status: status, now: now);
  ref.invalidate(executionDashboardProvider);
}

final class _ShellDestination {
  const _ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
