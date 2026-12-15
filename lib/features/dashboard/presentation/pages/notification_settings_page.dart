import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/notifications/notifications.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';

final class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

final class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    if (!ref.read(appSetupRepositoryProvider).isSessionAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go(AppRoute.pinVerification.path);
        }
      });
      return const Scaffold(body: Center(child: Text('Locked')));
    }
    final state = ref.watch(notificationStatusProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notification settings')),
      body: SafeArea(
        child: state.when(
          data: (status) => NotificationSettingsContent(
            status: status,
            busy: _busy,
            onEnabledChanged: (value) =>
                _apply(ref.read(notificationEngineProvider).setEnabled(value)),
            onPrivateTextChanged: (value) => _apply(
              ref
                  .read(notificationEngineProvider)
                  .setPrivateLockScreenText(value),
            ),
            onQuietHoursChanged: (start, end) => _apply(
              ref
                  .read(notificationEngineProvider)
                  .updateQuietHours(startHour: start, endHour: end),
            ),
            onKindChanged: (kind, value) => _apply(
              ref.read(notificationEngineProvider).setKindEnabled(kind, value),
            ),
            onRefresh: () =>
                _apply(ref.read(notificationEngineProvider).reconcile()),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text('Unable to load notification settings: $error'),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton(
                    onPressed: () => ref.invalidate(notificationStatusProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _apply(Future<dynamic> operation) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final result = await operation;
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    ref.invalidate(notificationStatusProvider);
    final failure = result.failureOrNull;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null ? 'Notification schedule updated' : failure.message,
        ),
      ),
    );
  }
}

final class NotificationSettingsContent extends StatelessWidget {
  const NotificationSettingsContent({
    required this.status,
    required this.onEnabledChanged,
    required this.onPrivateTextChanged,
    required this.onQuietHoursChanged,
    required this.onKindChanged,
    required this.onRefresh,
    this.busy = false,
    super.key,
  });

  final NotificationEngineStatus status;
  final bool busy;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<bool> onPrivateTextChanged;
  final void Function(int startHour, int endHour) onQuietHoursChanged;
  final void Function(NotificationKind kind, bool enabled) onKindChanged;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final preferences = status.preferences;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        Text(
          'Local Notification Engine',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Schedules are generated locally for the next seven days. No '
          'notification data is uploaded.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              SwitchListTile(
                title: const Text('Enable local reminders'),
                subtitle: Text(
                  status.permissionGranted
                      ? 'Android permission granted'
                      : 'Permission is requested only when you enable this',
                ),
                value: preferences.enabled && status.permissionGranted,
                onChanged: busy ? null : onEnabledChanged,
              ),
              ListTile(
                leading: const Icon(Icons.schedule_outlined),
                title: const Text('Active scheduled reminders'),
                trailing: Text(status.activeReminderCount.toString()),
              ),
              ListTile(
                leading: const Icon(Icons.refresh_outlined),
                title: const Text('Reconcile schedule'),
                subtitle: const Text('Refresh from current engine data'),
                onTap: busy ? null : onRefresh,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Privacy and quiet hours',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              SwitchListTile(
                title: const Text('Private lock-screen text'),
                subtitle: const Text(
                  'Show a generic D365OS message instead of reminder details',
                ),
                value: preferences.privateLockScreenText,
                onChanged: busy ? null : onPrivateTextChanged,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _HourSelector(
                        label: 'Quiet from',
                        value: preferences.quietHours.startHour,
                        enabled: !busy,
                        onChanged: (value) => onQuietHoursChanged(
                          value,
                          preferences.quietHours.endHour,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _HourSelector(
                        label: 'Quiet until',
                        value: preferences.quietHours.endHour,
                        enabled: !busy,
                        onChanged: (value) => onQuietHoursChanged(
                          preferences.quietHours.startHour,
                          value,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Reminder categories',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (final kind in NotificationKind.values)
                SwitchListTile(
                  dense: true,
                  title: Text(kind.label),
                  value: preferences.enabledKinds.contains(kind),
                  onChanged: busy
                      ? null
                      : (value) => onKindChanged(kind, value),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

final class _HourSelector extends StatelessWidget {
  const _HourSelector({
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int value;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: <DropdownMenuItem<int>>[
        for (var hour = 0; hour < 24; hour++)
          DropdownMenuItem<int>(
            value: hour,
            child: Text('${hour.toString().padLeft(2, '0')}:00'),
          ),
      ],
      onChanged: enabled
          ? (selected) {
              if (selected != null) {
                onChanged(selected);
              }
            }
          : null,
    );
  }
}
