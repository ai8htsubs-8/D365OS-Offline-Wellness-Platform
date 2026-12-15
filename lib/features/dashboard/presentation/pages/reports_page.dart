import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/reporting/reporting.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/visualization/visualization.dart';

final class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.read(appSetupRepositoryProvider).isSessionAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go(AppRoute.pinVerification.path);
        }
      });
      return const Scaffold(body: Center(child: Text('Locked')));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: const SafeArea(child: ReportsContent()),
    );
  }
}

final class ReportsContent extends ConsumerStatefulWidget {
  const ReportsContent({super.key});

  @override
  ConsumerState<ReportsContent> createState() => _ReportsContentState();
}

final class _ReportsContentState extends ConsumerState<ReportsContent> {
  ReportingPeriod _period = ReportingPeriod.sevenDays;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reportingReportProvider(_period));
    return CustomScrollView(
      key: const PageStorageKey<String>('reports-content'),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'Local Reporting Engine',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Bounded summaries from existing local snapshots. Reports '
                'do not change engine scores or upload personal data.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<ReportingPeriod>(
                segments: <ButtonSegment<ReportingPeriod>>[
                  for (final period in ReportingPeriod.values)
                    ButtonSegment<ReportingPeriod>(
                      value: period,
                      label: Text(period.label),
                    ),
                ],
                selected: <ReportingPeriod>{_period},
                onSelectionChanged: (selection) {
                  setState(() => _period = selection.single);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              state.when(
                data: (report) => _ReportView(
                  report: report,
                  onRefresh: () {
                    ref.invalidate(reportingReportProvider(_period));
                    ref.invalidate(recentReportsProvider);
                  },
                ),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stackTrace) => _ReportError(
                  message: error.toString(),
                  onRetry: () =>
                      ref.invalidate(reportingReportProvider(_period)),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ],
    );
  }
}

final class _ReportView extends StatelessWidget {
  const _ReportView({required this.report, required this.onRefresh});

  final LocalReport report;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        report.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text('${report.periodStart} to ${report.periodEnd}'),
                      Text('${report.sampleDays} recorded score day(s)'),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Regenerate report',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh_outlined),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Period averages', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        _ReportGrid(
          children: <Widget>[for (final kpi in report.kpis) KpiCard(kpi: kpi)],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Recorded trends', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        _ReportGrid(
          children: <Widget>[
            for (final trend in report.trends) TrendSummaryCard(trend: trend),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Insight timeline', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        TimelinePreview(items: report.timeline),
      ],
    );
  }
}

final class _ReportGrid extends StatelessWidget {
  const _ReportGrid({required this.children});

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

final class _ReportError extends StatelessWidget {
  const _ReportError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: <Widget>[
            Text('Unable to generate report: $message'),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
