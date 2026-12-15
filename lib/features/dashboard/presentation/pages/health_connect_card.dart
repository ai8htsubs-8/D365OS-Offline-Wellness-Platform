import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/health_connect/health_connect.dart';
import '../../../../core/theme/app_theme.dart';

final class HealthConnectCard extends ConsumerStatefulWidget {
  const HealthConnectCard({super.key});

  @override
  ConsumerState<HealthConnectCard> createState() => _HealthConnectCardState();
}

final class _HealthConnectCardState extends ConsumerState<HealthConnectCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(healthConnectStatusProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: status.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => _errorState(error),
            data: _content,
          ),
        ),
      ),
    );
  }

  Widget _content(HealthConnectStatus status) {
    final available =
        status.availability == HealthConnectAvailability.available;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(Icons.health_and_safety_outlined),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Health Connect',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Chip(
              label: Text(
                status.enabled && status.permissionGranted
                    ? 'Connected'
                    : healthConnectAvailabilityLabel(status.availability),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Read-only, local import for movement, vitals, sleep, and workouts. '
          'Manual D365OS entries always take priority.',
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Sync from Health Connect'),
          subtitle: Text(
            available
                ? 'Access is requested only when you turn this on.'
                : 'Health Connect must be available on this Android device.',
          ),
          value: status.enabled,
          onChanged: _busy || !available ? null : _setEnabled,
        ),
        if (!available)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _installOrUpdate,
              icon: const Icon(Icons.open_in_new),
              label: const Text('Install or update'),
            ),
          ),
        if (status.enabled)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              FilledButton.icon(
                onPressed: _busy || !status.canSync ? null : _syncNow,
                icon: const Icon(Icons.sync),
                label: Text(_busy ? 'Syncing…' : 'Sync now'),
              ),
              if (!status.permissionGranted)
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _setEnabled(true),
                  icon: const Icon(Icons.lock_open_outlined),
                  label: const Text('Grant access'),
                ),
              Text(
                status.permissionGranted
                    ? 'Read permissions granted'
                    : 'Permission required',
              ),
            ],
          ),
        if (status.lastRun != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Last sync: ${_formatTime(status.lastRun!.completedAt)} · '
            '${status.lastRun!.fetchedCount} fetched, '
            '${status.lastRun!.insertedCount} new',
          ),
          if (status.lastRun!.message case final message?)
            Text(message, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (status.sourceNames.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Data sources: ${status.sourceNames.join(', ')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Text(
          'If the Urban Lyf companion app exposes no Health Connect records, '
          'manual tracking remains fully available.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _errorState(Object error) {
    return Row(
      children: <Widget>[
        const Icon(Icons.error_outline),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text('Health Connect status unavailable: $error')),
        IconButton(
          onPressed: () => ref.invalidate(healthConnectStatusProvider),
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Future<void> _setEnabled(bool enabled) {
    return _run(
      () => ref.read(healthConnectControllerProvider).setEnabled(enabled),
    );
  }

  Future<void> _syncNow() {
    return _run(() => ref.read(healthConnectControllerProvider).syncNow());
  }

  Future<void> _installOrUpdate() {
    return _run(
      () => ref.read(healthConnectControllerProvider).installOrUpdate(),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  String _formatTime(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
