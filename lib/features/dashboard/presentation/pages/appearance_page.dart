import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/appearance/appearance.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/dashboard_widgets.dart';

final class AppearancePage extends ConsumerStatefulWidget {
  const AppearancePage({super.key});

  @override
  ConsumerState<AppearancePage> createState() => _AppearancePageState();
}

final class _AppearancePageState extends ConsumerState<AppearancePage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appearanceDashboardProvider);
    return state.when(
      data: (dashboard) => _AppearanceScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(child: _todaySection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _beardSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _buzzCutSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _skinSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _scalpSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _photosSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _scoreSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _recommendationsSection(dashboard.snapshot)),
          SliverToBoxAdapter(child: _warningsSection(dashboard.snapshot)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
      loading: () => const LoadingWidget(),
      error: (error, stackTrace) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(appearanceDashboardProvider),
      ),
    );
  }

  Widget _todaySection(AppearanceSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Today\'s Appearance',
          trailing: StatusChip(
            label: snapshot.localDate,
            icon: Icons.calendar_today_outlined,
          ),
        ),
        _AppearanceGrid(
          children: <Widget>[
            _MetricTile(
              title: 'Appearance',
              value: _score(snapshot.score.overall),
              helper: 'Overall visible transformation',
              icon: Icons.face_outlined,
            ),
            _MetricTile(
              title: 'Routine completion',
              value: _score(snapshot.score.routineCompletion),
              helper: 'Core appearance tasks',
              icon: Icons.task_alt_outlined,
            ),
            _MetricTile(
              title: 'Consistency',
              value: _score(snapshot.score.consistency),
              helper: 'Recent routine rhythm',
              icon: Icons.repeat_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _beardSection(AppearanceSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Beard'),
        _AppearanceGrid(
          children: <Widget>[
            _MetricTile(
              title: 'Beard score',
              value: _score(snapshot.score.beard),
              helper: 'Trim, line-up, wash, oil, brush',
              icon: Icons.content_cut_outlined,
            ),
            _MetricTile(
              title: 'Last trim',
              value: snapshot.beardProfile.lastTrimDate ?? 'Pending',
              helper: 'Trim frequency signal',
              icon: Icons.event_available_outlined,
            ),
            _MetricTile(
              title: 'Last line-up',
              value: snapshot.beardProfile.lastLineUpDate ?? 'Pending',
              helper: 'Line definition signal',
              icon: Icons.linear_scale_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buzzCutSection(AppearanceSnapshot snapshot) {
    final schedule = snapshot.buzzCutSchedule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Buzz Cut',
          trailing: StatusChip(
            label: schedule.isOverdue ? 'Overdue' : 'On schedule',
            icon: Icons.schedule_outlined,
          ),
        ),
        _AppearanceGrid(
          children: <Widget>[
            _MetricTile(
              title: 'Buzz cut score',
              value: _score(snapshot.score.buzzCut),
              helper: '1-guard schedule',
              icon: Icons.speed_outlined,
            ),
            _MetricTile(
              title: 'Last cut',
              value: schedule.lastCutDate ?? 'Pending',
              helper: '${schedule.recommendedIntervalDays}-day interval',
              icon: Icons.history_outlined,
            ),
            _MetricTile(
              title: 'Next cut',
              value: schedule.nextCutDate ?? 'Pending',
              helper: schedule.isOverdue
                  ? '${schedule.daysOverdue} days overdue'
                  : '${schedule.daysUntilDue} days remaining',
              icon: Icons.event_repeat_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _skinSection(AppearanceSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Skin'),
        _AppearanceGrid(
          children: <Widget>[
            _MetricTile(
              title: 'Skin routine',
              value: _score(snapshot.score.skinRoutineCompletion),
              helper: 'Face wash, moisturizer, sunscreen, night care',
              icon: Icons.spa_outlined,
            ),
            _MetricTile(
              title: 'Last face wash',
              value: snapshot.skinProfile.lastFaceWashDate ?? 'Pending',
              helper: 'Daily foundation',
              icon: Icons.water_drop_outlined,
            ),
            _MetricTile(
              title: 'Last sunscreen',
              value: snapshot.skinProfile.lastSunscreenDate ?? 'Pending',
              helper: 'Daytime protection',
              icon: Icons.wb_sunny_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _scalpSection(AppearanceSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Scalp'),
        _AppearanceGrid(
          children: <Widget>[
            _MetricTile(
              title: 'Scalp routine',
              value: _score(snapshot.score.scalpRoutineCompletion),
              helper: 'Wash, massage, moisturize, sun protection',
              icon: Icons.self_improvement_outlined,
            ),
            _MetricTile(
              title: 'Last wash',
              value: snapshot.scalpProfile.lastWashDate ?? 'Pending',
              helper: 'Scalp care routine',
              icon: Icons.water_drop_outlined,
            ),
            _MetricTile(
              title: 'Last massage',
              value: snapshot.scalpProfile.lastMassageDate ?? 'Pending',
              helper: 'Scalp care rhythm',
              icon: Icons.touch_app_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _photosSection(AppearanceSnapshot snapshot) {
    final photos = snapshot.progressPhotoSession.photos;
    final firstPhoto = photos.isEmpty ? null : photos.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: 'Progress Photos',
          trailing: StatusChip(
            label: '${photos.length}/${AppearancePhotoType.values.length}',
            icon: Icons.photo_library_outlined,
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : () => _savePhoto(
                        photoType: AppearancePhotoType.front,
                        title: 'Capture',
                      ),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Capture'),
            ),
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => _savePhoto(
                        photoType: AppearancePhotoType.front,
                        title: 'Select existing',
                      ),
              icon: const Icon(Icons.folder_open_outlined),
              label: const Text('Select existing'),
            ),
            OutlinedButton.icon(
              onPressed: _busy || firstPhoto?.id == null
                  ? null
                  : () => _replacePhoto(firstPhoto!.id!),
              icon: const Icon(Icons.swap_horiz_outlined),
              label: const Text('Replace'),
            ),
            OutlinedButton.icon(
              onPressed: _busy || firstPhoto?.id == null
                  ? null
                  : () => _deletePhoto(firstPhoto!.id!),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (photos.isEmpty)
          const EmptyStateWidget(
            title: 'No progress photos',
            message: 'Add local photo paths when a session is ready.',
          )
        else
          _AppearanceGrid(
            children: <Widget>[
              for (final photo in photos)
                _MetricTile(
                  title: _photoLabel(photo.photoType),
                  value: photo.filePath,
                  helper: photo.localDate,
                  icon: Icons.image_outlined,
                ),
            ],
          ),
      ],
    );
  }

  Widget _scoreSection(AppearanceSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Appearance Score'),
        _AppearanceGrid(
          children: <Widget>[
            ProgressCard(
              title: 'Overall appearance',
              value: snapshot.score.overall / 100,
              label: 'Beard, buzz cut, skin, scalp, photos, and consistency.',
              icon: Icons.insights_outlined,
            ),
            ProgressCard(
              title: 'Photo compliance',
              value: snapshot.score.photoCompliance / 100,
              label: 'Front, left, right, top, and full body metadata.',
              icon: Icons.photo_camera_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _recommendationsSection(AppearanceSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Recommendations'),
        _AppearanceGrid(
          children: <Widget>[
            for (final item in snapshot.recommendations)
              _MetricTile(
                title: item.title,
                value: item.message,
                helper: 'Priority ${item.priority + 1}',
                icon: Icons.tips_and_updates_outlined,
              ),
          ],
        ),
      ],
    );
  }

  Widget _warningsSection(AppearanceSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionHeader(title: 'Warnings'),
        if (snapshot.warnings.isEmpty)
          const EmptyStateWidget(
            title: 'No appearance warnings',
            message: 'Appearance signals are stable for this date.',
          )
        else
          _AppearanceGrid(
            children: <Widget>[
              for (final warning in snapshot.warnings)
                _MetricTile(
                  title: warning.title,
                  value: warning.message,
                  helper: warning.source,
                  icon: Icons.warning_amber_outlined,
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _savePhoto({
    required AppearancePhotoType photoType,
    required String title,
  }) async {
    final path = await _promptPath(title);
    if (path == null || path.trim().isEmpty) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(appearanceControllerProvider)
          .saveProgressPhoto(photoType: photoType, filePath: path);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _replacePhoto(int id) async {
    final path = await _promptPath('Replace');
    if (path == null || path.trim().isEmpty) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(appearanceControllerProvider)
          .replaceProgressPhoto(id: id, filePath: path);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _deletePhoto(int id) async {
    setState(() => _busy = true);
    try {
      await ref.read(appearanceControllerProvider).deleteProgressPhoto(id);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<String?> _promptPath(String title) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Local file path'),
          autofocus: true,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}

final class _AppearanceScrollView extends StatelessWidget {
  const _AppearanceScrollView({required this.slivers});

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey<String>('appearance-page'),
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

final class _AppearanceGrid extends StatelessWidget {
  const _AppearanceGrid({required this.children});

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

final class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.title,
    required this.value,
    required this.helper,
    required this.icon,
  });

  final String title;
  final String value;
  final String helper;
  final IconData icon;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: AppIconSizes.md),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(helper, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

String _score(double value) => '${value.round()}%';

String _photoLabel(AppearancePhotoType type) {
  return switch (type) {
    AppearancePhotoType.front => 'Front',
    AppearancePhotoType.left => 'Left',
    AppearancePhotoType.right => 'Right',
    AppearancePhotoType.top => 'Top',
    AppearancePhotoType.fullBody => 'Full body',
  };
}
