import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/dependency_providers.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/execution_dashboard_controller.dart';
import '../widgets/dashboard_widgets.dart';
import 'secondary_pages.dart';

final class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(executionDashboardProvider);
    return DashboardFeaturePage(
      title: 'Settings',
      child: state.when(
        data: (dashboard) => _SettingsContent(
          settings: dashboard.settings,
          themeMode: ref.watch(themeManagerProvider),
          onThemeChanged: ref.read(themeManagerProvider.notifier).setThemeMode,
        ),
        loading: () => const LoadingWidget(),
        error: (error, stackTrace) => ErrorStateWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(executionDashboardProvider),
        ),
      ),
    );
  }
}

final class _SettingsContent extends StatelessWidget {
  const _SettingsContent({
    required this.settings,
    required this.themeMode,
    required this.onThemeChanged,
  });
  final SettingsDashboardSummary settings;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const PageStorageKey<String>('settings-page'),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Manage your experience',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Privacy-sensitive controls stay local to this device.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _SettingsGroup(
                title: 'Security',
                icon: Icons.security_outlined,
                children: <Widget>[
                  _SettingsTile(
                    title: 'PIN protection',
                    subtitle: settings.securitySummary,
                    icon: Icons.pin_outlined,
                  ),
                  _SettingsTile(
                    title: 'Biometrics',
                    subtitle: settings.biometricSummary,
                    icon: Icons.fingerprint,
                  ),
                  _SettingsTile(
                    title: 'Auto lock',
                    subtitle: settings.autoLockSummary,
                    icon: Icons.lock_clock_outlined,
                  ),
                ],
              ),
              _SettingsGroup(
                title: 'Profile',
                icon: Icons.person_outline,
                children: <Widget>[
                  _SettingsTile(
                    title: 'Personal profile',
                    subtitle: 'Goals, schedule, modules, and personalization',
                    icon: Icons.badge_outlined,
                    onTap: () => context.push(AppRoute.profile.path),
                  ),
                ],
              ),
              _SettingsGroup(
                title: 'Notifications',
                icon: Icons.notifications_outlined,
                children: <Widget>[
                  _SettingsTile(
                    title: 'Reminder settings',
                    subtitle: 'Schedule, privacy, quiet hours, and categories',
                    icon: Icons.notifications_active_outlined,
                    onTap: () => context.push(AppRoute.notifications.path),
                  ),
                ],
              ),
              _SettingsGroup(
                title: 'Health',
                icon: Icons.favorite_border,
                children: <Widget>[
                  _SettingsTile(
                    title: 'Daily targets',
                    subtitle: settings.targetSummary,
                    icon: Icons.track_changes_outlined,
                  ),
                  _SettingsTile(
                    title: 'Health Connect',
                    subtitle: 'Permission, sources, and last synchronization',
                    icon: Icons.sync_outlined,
                    onTap: () =>
                        context.push(AppRoute.healthConnectStatus.path),
                  ),
                ],
              ),
              _SettingsGroup(
                title: 'Appearance',
                icon: Icons.palette_outlined,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Theme',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SegmentedButton<ThemeMode>(
                            segments: const <ButtonSegment<ThemeMode>>[
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                icon: Icon(Icons.brightness_auto_outlined),
                                label: Text('System'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode_outlined),
                                label: Text('Light'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode_outlined),
                                label: Text('Dark'),
                              ),
                            ],
                            selected: <ThemeMode>{themeMode},
                            onSelectionChanged: (selection) =>
                                onThemeChanged(selection.first),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              _SettingsGroup(
                title: 'System',
                icon: Icons.settings_suggest_outlined,
                children: <Widget>[
                  _SettingsTile(
                    title: 'Journey start',
                    subtitle: settings.journeyStartDate ?? 'Not set',
                    icon: Icons.event_outlined,
                  ),
                  _SettingsTile(
                    title: 'App version',
                    subtitle: settings.appVersion,
                    icon: Icons.apps_outlined,
                  ),
                  _SettingsTile(
                    title: 'Database schema',
                    subtitle: settings.databaseVersion,
                    icon: Icons.storage_outlined,
                  ),
                  _SettingsTile(
                    title: 'Engine versions',
                    subtitle:
                        'Knowledge ${settings.knowledgeVersion} Â· Planning ${settings.planningEngineVersion}',
                    icon: Icons.account_tree_outlined,
                  ),
                ],
              ),
              _SettingsGroup(
                title: 'About',
                icon: Icons.info_outline,
                children: <Widget>[
                  _SettingsTile(
                    title: 'About D365OS',
                    subtitle: 'Purpose, privacy, and version information',
                    icon: Icons.info_outline,
                    onTap: () => context.push(AppRoute.about.path),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

final class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: AppIconSizes.sm),
              const SizedBox(width: AppSpacing.sm),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: <Widget>[
                for (
                  var index = 0;
                  index < children.length;
                  index++
                ) ...<Widget>[
                  children[index],
                  if (index < children.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 64,
      leading: Icon(icon, size: AppIconSizes.md),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: onTap == null
          ? const Icon(Icons.lock_outline, size: AppIconSizes.sm)
          : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
