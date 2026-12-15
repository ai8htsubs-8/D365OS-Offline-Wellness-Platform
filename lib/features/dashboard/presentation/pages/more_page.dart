import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';

final class MorePage extends StatelessWidget {
  const MorePage({super.key});

  static const List<_MoreItem> _items = <_MoreItem>[
    _MoreItem(
      label: 'Workout',
      description: 'Today\'s training and session history',
      icon: Icons.fitness_center_outlined,
      route: AppRoute.workout,
    ),
    _MoreItem(
      label: 'Nutrition',
      description: 'Meals, targets, and quick logging',
      icon: Icons.restaurant_menu_outlined,
      route: AppRoute.nutrition,
    ),
    _MoreItem(
      label: 'Appearance',
      description: 'Routines and progress records',
      icon: Icons.face_outlined,
      route: AppRoute.appearance,
    ),
    _MoreItem(
      label: 'Recovery',
      description: 'Readiness, factors, and guidance',
      icon: Icons.spa_outlined,
      route: AppRoute.recovery,
    ),
    _MoreItem(
      label: 'Reports',
      description: 'Seven and thirty day summaries',
      icon: Icons.summarize_outlined,
      route: AppRoute.reports,
    ),
    _MoreItem(
      label: 'Review',
      description: 'History, corrections, and integrity',
      icon: Icons.fact_check_outlined,
      route: AppRoute.review,
    ),
    _MoreItem(
      label: 'Notifications',
      description: 'Reminder schedule and quiet hours',
      icon: Icons.notifications_outlined,
      route: AppRoute.notifications,
    ),
    _MoreItem(
      label: 'Settings',
      description: 'Security, health, and system options',
      icon: Icons.settings_outlined,
      route: AppRoute.settings,
    ),
    _MoreItem(
      label: 'Future',
      description: 'Reserved capabilities and boundaries',
      icon: Icons.upcoming_outlined,
      route: AppRoute.futureFeatures,
    ),
    _MoreItem(
      label: 'Health Connect Status',
      description: 'Permissions, sources, and last sync',
      icon: Icons.sync_outlined,
      route: AppRoute.healthConnectStatus,
    ),
    _MoreItem(
      label: 'About',
      description: 'App purpose, privacy, and versions',
      icon: Icons.info_outline,
      route: AppRoute.about,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey<String>('more-page'),
      slivers: <Widget>[
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverConstrainedCrossAxis(
            maxExtent: 980,
            sliver: SliverMainAxisGroup(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Tools and settings',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Open focused areas without crowding your daily navigation.',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 360,
                    mainAxisExtent: 176,
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _MoreTile(item: _items[index]),
                    childCount: _items.length,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.xl),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class _MoreTile extends StatelessWidget {
  const _MoreTile({required this.item});

  final _MoreItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '${item.label}. ${item.description}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(item.route.path),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(item.icon, size: AppIconSizes.md),
                ),
                const Spacer(),
                Text(
                  item.label,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _MoreItem {
  const _MoreItem({
    required this.label,
    required this.description,
    required this.icon,
    required this.route,
  });

  final String label;
  final String description;
  final IconData icon;
  final AppRoute route;
}
