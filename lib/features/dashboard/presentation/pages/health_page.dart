import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/enums/database_enums.dart';
import '../../../../core/health_engine/health_engine.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/visualization/visualization.dart';
import '../widgets/dashboard_widgets.dart';

final class HealthPage extends ConsumerWidget {
  const HealthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(healthSummaryProvider);
    final visualization = ref.watch(visualizationEngineServiceProvider);
    return state.when(
      data: (summary) =>
          _HealthContent(summary: summary, visualization: visualization),
      loading: () => const LoadingWidget(),
      error: (error, stackTrace) => ErrorStateWidget(
        message: error.toString(),
        onRetry: () => ref.invalidate(healthSummaryProvider),
      ),
    );
  }
}

final class _HealthContent extends ConsumerWidget {
  const _HealthContent({required this.summary, required this.visualization});

  final HealthSummary summary;
  final VisualizationEngineService visualization;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _HealthScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(child: _summarySection(summary, visualization)),
        SliverToBoxAdapter(
          child: _MetricSection(
            title: 'Movement',
            actionLabel: 'Log steps',
            actionIcon: Icons.add,
            onAction: () => _openSteps(context, ref),
            children: <Widget>[
              _MetricTile(
                title: 'Steps',
                value: summary.steps.toString(),
                helper: 'Target ${summary.stepsTarget}',
                icon: Icons.directions_walk_outlined,
              ),
              _MetricTile(
                title: 'Distance',
                value: '${summary.distanceKm.toStringAsFixed(2)} km',
                helper: summary.movementFromHealthConnect
                    ? 'Health Connect total today'
                    : 'Manual total today',
                icon: Icons.route_outlined,
              ),
              _MetricTile(
                title: 'Calories',
                value: summary.caloriesBurned.toStringAsFixed(0),
                helper: summary.movementFromHealthConnect
                    ? 'Health Connect total today'
                    : 'Estimated manual burn',
                icon: Icons.local_fire_department_outlined,
              ),
              _MetricTile(
                title: 'Imported workouts',
                value: summary.healthConnectWorkoutCount.toString(),
                helper: 'Health Connect sessions today',
                icon: Icons.fitness_center_outlined,
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(child: _hydrationSection(context, ref, summary)),
        SliverToBoxAdapter(
          child: _MetricSection(
            title: 'Sleep',
            actionLabel: 'Log sleep',
            actionIcon: Icons.add,
            onAction: () => _openSleep(context, ref),
            children: <Widget>[
              _MetricTile(
                title: 'Duration',
                value: _formatMinutes(summary.sleepMinutes),
                helper: 'Target ${_formatMinutes(summary.sleepTargetMinutes)}',
                icon: Icons.bedtime_outlined,
              ),
              _MetricTile(
                title: 'Quality',
                value: summary.sleepQuality == null
                    ? 'Not logged'
                    : _sleepQualityLabel(summary.sleepQuality!),
                helper: 'Manual recovery signal',
                icon: Icons.nightlight_round_outlined,
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: _MetricSection(
            title: 'Smoking',
            actionLabel: 'Log smoking',
            actionIcon: Icons.add,
            onAction: () => _openSmoking(context, ref),
            children: <Widget>[
              _MetricTile(
                title: 'Cigarettes',
                value: summary.smokingTracked
                    ? summary.cigaretteCount.toString()
                    : 'Not logged',
                helper: 'Today only',
                icon: Icons.smoke_free_outlined,
              ),
              _MetricTile(
                title: 'Reduction signal',
                value: _smokingSignalLabel(summary.smokingReductionSignal),
                helper: 'Compared with previous logged day',
                icon: Icons.trending_down_outlined,
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: _MetricSection(
            title: 'Vitals',
            actionLabel: 'Record vital',
            actionIcon: Icons.add,
            onAction: () => _openVital(context, ref),
            children: <Widget>[
              _MetricTile(
                title: 'Heart rate',
                value: _formatNullable(summary.latestHeartRate, 'bpm'),
                helper: 'Latest manual reading',
                icon: Icons.favorite_border,
              ),
              _MetricTile(
                title: 'Resting HR',
                value: _formatNullable(summary.latestRestingHeartRate, 'bpm'),
                helper: 'Latest manual reading',
                icon: Icons.self_improvement_outlined,
              ),
              _MetricTile(
                title: 'SpO2',
                value: _formatNullable(summary.latestSpo2, '%'),
                helper: 'Latest manual reading',
                icon: Icons.air_outlined,
              ),
              _MetricTile(
                title: 'Stress',
                value: _formatNullable(summary.latestStress, 'score'),
                helper: '0 to 100 manual score',
                icon: Icons.psychology_outlined,
              ),
              _MetricTile(
                title: 'HRV',
                value: _formatNullable(summary.latestHrv, 'ms'),
                helper: 'Latest manual reading',
                icon: Icons.monitor_heart_outlined,
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: _MetricSection(
            title: 'Measurements',
            actionLabel: 'Record',
            actionIcon: Icons.add,
            onAction: () => _openMeasurements(context, ref),
            children: <Widget>[
              _MetricTile(
                title: 'Weight',
                value: _formatNullable(summary.weightKg, 'kg'),
                helper: 'Latest measurement',
                icon: Icons.monitor_weight_outlined,
              ),
              _MetricTile(
                title: 'Waist',
                value: _formatNullable(summary.waistIn, 'in'),
                helper: 'Latest measurement',
                icon: Icons.straighten_outlined,
              ),
              _MetricTile(
                title: 'Chest',
                value: _formatNullable(summary.chestIn, 'in'),
                helper: 'Latest measurement',
                icon: Icons.accessibility_new_outlined,
              ),
              _MetricTile(
                title: 'Biceps',
                value: _formatNullable(summary.bicepsIn, 'in'),
                helper: 'Latest measurement',
                icon: Icons.fitness_center_outlined,
              ),
              _MetricTile(
                title: 'Neck',
                value: _formatNullable(summary.neckIn, 'in'),
                helper: 'Latest measurement',
                icon: Icons.straighten_outlined,
              ),
              _MetricTile(
                title: 'Body fat',
                value: _formatNullable(summary.bodyFatPercent, '%'),
                helper: 'Latest estimate',
                icon: Icons.percent_outlined,
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: _relatedHealthSection(
            context,
            title: 'Nutrition',
            description:
                'Review meal progress, targets, and today\'s nutrition guidance.',
            icon: Icons.restaurant_menu_outlined,
            route: AppRoute.nutrition,
          ),
        ),
        SliverToBoxAdapter(
          child: _relatedHealthSection(
            context,
            title: 'Recovery',
            description:
                'Review readiness, recovery factors, and the next recovery action.',
            icon: Icons.spa_outlined,
            route: AppRoute.recovery,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    );
  }
}

Widget _summarySection(
  HealthSummary summary,
  VisualizationEngineService visualization,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      SectionHeader(
        title: 'Health Summary',
        trailing: StatusChip(
          label: summary.localDate,
          icon: Icons.calendar_today_outlined,
        ),
      ),
      _HealthGrid(
        children: <Widget>[
          ProgressRing(
            ring: visualization.percentRing(
              label: 'Overall health',
              percent: summary.overallHealthCompletionPercent,
              helper: 'Movement, hydration, sleep, and smoking log readiness.',
            ),
          ),
        ],
      ),
      if (summary.warnings.isNotEmpty || summary.recommendations.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: _HealthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final warning in summary.warnings)
                  _BulletRow(icon: Icons.warning_amber_outlined, text: warning),
                for (final recommendation in summary.recommendations)
                  _BulletRow(
                    icon: Icons.check_circle_outline,
                    text: recommendation,
                  ),
              ],
            ),
          ),
        ),
    ],
  );
}

Widget _relatedHealthSection(
  BuildContext context, {
  required String title,
  required String description,
  required IconData icon,
  required AppRoute route,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      SectionHeader(
        title: title,
        trailing: TextButton.icon(
          onPressed: () => context.push(route.path),
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Open'),
        ),
      ),
      _HealthCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: AppIconSizes.lg),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _hydrationSection(
  BuildContext context,
  WidgetRef ref,
  HealthSummary summary,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      SectionHeader(
        title: 'Hydration',
        trailing: FilledButton.icon(
          onPressed: () => _openWater(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('Add water'),
        ),
      ),
      _HealthCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _MetricHeader(
              icon: Icons.water_drop_outlined,
              title: '${summary.waterMl} ml',
              subtitle: 'Target ${summary.waterTargetMl} ml',
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: LinearProgressIndicator(
                value: summary.waterCompletionPercent.clamp(0, 1),
                minHeight: 9,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final amount in const <int>[250, 500, 750, 1000])
                  ActionChip(
                    avatar: const Icon(Icons.add, size: AppIconSizes.sm),
                    label: Text('$amount ml'),
                    onPressed: () => _runHealthAction(
                      context,
                      () => ref
                          .read(waterTrackerControllerProvider)
                          .addWater(amount),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

Future<void> _openWater(BuildContext context, WidgetRef ref) {
  final amount = TextEditingController();
  return _showEntrySheet(
    context,
    title: 'Add water',
    controllers: <TextEditingController>[amount],
    fields: <Widget>[
      _NumberField(controller: amount, label: 'Amount ml', allowDecimal: false),
    ],
    onSave: () => ref
        .read(waterTrackerControllerProvider)
        .addWater(_requiredInt(amount, 'Enter water in milliliters.')),
  );
}

Future<void> _openSleep(BuildContext context, WidgetRef ref) {
  final duration = TextEditingController();
  final quality = ValueNotifier<SleepQuality>(SleepQuality.good);
  return _showEntrySheet(
    context,
    title: 'Log sleep',
    controllers: <TextEditingController>[duration],
    disposables: <VoidCallback>[quality.dispose],
    fields: <Widget>[
      _NumberField(
        controller: duration,
        label: 'Duration minutes',
        allowDecimal: false,
      ),
      ValueListenableBuilder<SleepQuality>(
        valueListenable: quality,
        builder: (context, value, child) =>
            DropdownButtonFormField<SleepQuality>(
              initialValue: value,
              decoration: const InputDecoration(labelText: 'Sleep quality'),
              items: SleepQuality.values
                  .map(
                    (item) => DropdownMenuItem<SleepQuality>(
                      value: item,
                      child: Text(_sleepQualityLabel(item)),
                    ),
                  )
                  .toList(),
              onChanged: (next) {
                if (next != null) quality.value = next;
              },
            ),
      ),
    ],
    onSave: () => ref
        .read(sleepTrackerControllerProvider)
        .save(
          durationMinutes: _requiredInt(
            duration,
            'Enter sleep duration in minutes.',
          ),
          quality: quality.value,
        ),
  );
}

Future<void> _openSteps(BuildContext context, WidgetRef ref) {
  final steps = TextEditingController();
  final distance = TextEditingController();
  final calories = TextEditingController();
  return _showEntrySheet(
    context,
    title: 'Log steps',
    controllers: <TextEditingController>[steps, distance, calories],
    fields: <Widget>[
      _NumberField(controller: steps, label: 'Steps', allowDecimal: false),
      _NumberField(
        controller: distance,
        label: 'Distance km',
        allowDecimal: true,
      ),
      _NumberField(
        controller: calories,
        label: 'Calories burned',
        allowDecimal: true,
      ),
    ],
    onSave: () => ref
        .read(stepTrackerControllerProvider)
        .save(
          steps: _requiredInt(steps, 'Enter steps.'),
          distanceKm: _requiredDouble(
            distance,
            'Enter distance in kilometers.',
          ),
          caloriesBurned: _requiredDouble(calories, 'Enter calories burned.'),
        ),
  );
}

Future<void> _openSmoking(BuildContext context, WidgetRef ref) {
  final count = TextEditingController();
  final craving = TextEditingController();
  final notes = TextEditingController();
  return _showEntrySheet(
    context,
    title: 'Log smoking',
    controllers: <TextEditingController>[count, craving, notes],
    fields: <Widget>[
      _NumberField(
        controller: count,
        label: 'Cigarette count',
        allowDecimal: false,
      ),
      _NumberField(
        controller: craving,
        label: 'Craving level 1-10',
        allowDecimal: false,
        required: false,
      ),
      TextField(
        controller: notes,
        decoration: const InputDecoration(labelText: 'Trigger notes'),
        minLines: 1,
        maxLines: 3,
      ),
    ],
    onSave: () => ref
        .read(smokingTrackerControllerProvider)
        .save(
          cigaretteCount: _requiredInt(count, 'Enter cigarette count.'),
          cravingLevel: _optionalInt(
            craving,
            'Enter craving as a whole number.',
          ),
          triggerNotes: _emptyToNull(notes.text),
        ),
  );
}

Future<void> _openMeasurements(BuildContext context, WidgetRef ref) {
  final weight = TextEditingController();
  final waist = TextEditingController();
  final chest = TextEditingController();
  final biceps = TextEditingController();
  final neck = TextEditingController();
  final bodyFat = TextEditingController();
  final notes = TextEditingController();
  return _showEntrySheet(
    context,
    title: 'Record measurements',
    controllers: <TextEditingController>[
      weight,
      waist,
      chest,
      biceps,
      neck,
      bodyFat,
      notes,
    ],
    fields: <Widget>[
      _NumberField(
        controller: weight,
        label: 'Weight kg',
        allowDecimal: true,
        required: false,
      ),
      _NumberField(
        controller: waist,
        label: 'Waist in',
        allowDecimal: true,
        required: false,
      ),
      _NumberField(
        controller: chest,
        label: 'Chest in',
        allowDecimal: true,
        required: false,
      ),
      _NumberField(
        controller: biceps,
        label: 'Biceps in',
        allowDecimal: true,
        required: false,
      ),
      _NumberField(
        controller: neck,
        label: 'Neck in',
        allowDecimal: true,
        required: false,
      ),
      _NumberField(
        controller: bodyFat,
        label: 'Body fat %',
        allowDecimal: true,
        required: false,
      ),
      TextField(
        controller: notes,
        decoration: const InputDecoration(labelText: 'Notes'),
        minLines: 1,
        maxLines: 3,
      ),
    ],
    onSave: () => ref
        .read(measurementTrackerControllerProvider)
        .save(
          weightKg: _optionalDouble(weight, 'Use a valid weight.'),
          waistIn: _optionalDouble(waist, 'Use a valid waist value.'),
          chestIn: _optionalDouble(chest, 'Use a valid chest value.'),
          bicepsIn: _optionalDouble(biceps, 'Use a valid biceps value.'),
          neckIn: _optionalDouble(neck, 'Use a valid neck value.'),
          bodyFatPercent: _optionalDouble(
            bodyFat,
            'Use a valid body fat value.',
          ),
          notes: _emptyToNull(notes.text),
        ),
  );
}

Future<void> _openVital(BuildContext context, WidgetRef ref) {
  final value = TextEditingController();
  final notes = TextEditingController();
  final metric = ValueNotifier<HealthMetricType>(HealthMetricType.heartRate);
  return _showEntrySheet(
    context,
    title: 'Record vital',
    controllers: <TextEditingController>[value, notes],
    disposables: <VoidCallback>[metric.dispose],
    fields: <Widget>[
      ValueListenableBuilder<HealthMetricType>(
        valueListenable: metric,
        builder: (context, selected, child) =>
            DropdownButtonFormField<HealthMetricType>(
              initialValue: selected,
              decoration: const InputDecoration(labelText: 'Metric'),
              items:
                  const <HealthMetricType>[
                        HealthMetricType.heartRate,
                        HealthMetricType.restingHeartRate,
                        HealthMetricType.spo2,
                        HealthMetricType.stress,
                        HealthMetricType.hrv,
                      ]
                      .map(
                        (item) => DropdownMenuItem<HealthMetricType>(
                          value: item,
                          child: Text(_metricLabel(item)),
                        ),
                      )
                      .toList(),
              onChanged: (next) {
                if (next != null) metric.value = next;
              },
            ),
      ),
      ValueListenableBuilder<HealthMetricType>(
        valueListenable: metric,
        builder: (context, selected, child) => _NumberField(
          controller: value,
          label: 'Value ${_unitForMetric(selected)}',
          allowDecimal: true,
        ),
      ),
      TextField(
        controller: notes,
        decoration: const InputDecoration(labelText: 'Notes'),
        minLines: 1,
        maxLines: 3,
      ),
    ],
    onSave: () => ref
        .read(vitalsTrackerControllerProvider)
        .save(
          metricType: metric.value,
          value: _requiredDouble(value, 'Enter a valid vital value.'),
          unit: _unitForMetric(metric.value),
          notes: _emptyToNull(notes.text),
        ),
  );
}

Future<void> _showEntrySheet(
  BuildContext context, {
  required String title,
  required List<Widget> fields,
  required Future<void> Function() onSave,
  List<TextEditingController> controllers = const <TextEditingController>[],
  List<VoidCallback> disposables = const <VoidCallback>[],
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) =>
        _EntrySheet(title: title, fields: fields, onSave: onSave),
  ).whenComplete(() {
    for (final controller in controllers) {
      controller.dispose();
    }
    for (final dispose in disposables) {
      dispose();
    }
  });
}

final class _EntrySheet extends StatefulWidget {
  const _EntrySheet({
    required this.title,
    required this.fields,
    required this.onSave,
  });

  final String title;
  final List<Widget> fields;
  final Future<void> Function() onSave;

  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

final class _EntrySheetState extends State<_EntrySheet> {
  String? _error;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final field in widget.fields)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: field,
              ),
            if (_error != null)
              Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: AppIconSizes.sm,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_saving ? 'Saving' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave();
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = _friendlyError(error);
        });
      }
    }
  }
}

final class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.allowDecimal,
    this.required = true,
  });

  final TextEditingController controller;
  final String label;
  final bool allowDecimal;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: required ? label : '$label optional',
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(
          allowDecimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
        ),
      ],
    );
  }
}

final class _MetricSection extends StatelessWidget {
  const _MetricSection({
    required this.title,
    required this.children,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final String title;
  final List<Widget> children;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: title,
          trailing: FilledButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon),
            label: Text(actionLabel),
          ),
        ),
        _HealthGrid(children: children),
      ],
    );
  }
}

final class _HealthScrollView extends StatelessWidget {
  const _HealthScrollView({required this.slivers});

  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      key: const PageStorageKey<String>('health-page'),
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

final class _HealthGrid extends StatelessWidget {
  const _HealthGrid({required this.children});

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
    return _HealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _MetricHeader(icon: icon, title: value, subtitle: title),
          const SizedBox(height: AppSpacing.sm),
          Text(helper, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

final class _MetricHeader extends StatelessWidget {
  const _MetricHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: AppIconSizes.md),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

final class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: AppElevation.sm,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.68),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: child,
      ),
    );
  }
}

final class _BulletRow extends StatelessWidget {
  const _BulletRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: AppIconSizes.sm),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

Future<void> _runHealthAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Health entry saved')));
    }
  } on Object catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyError(error))));
    }
  }
}

int _requiredInt(TextEditingController controller, String message) {
  final value = int.tryParse(controller.text.trim());
  if (value == null) throw FormatException(message);
  return value;
}

double _requiredDouble(TextEditingController controller, String message) {
  final value = double.tryParse(controller.text.trim());
  if (value == null) throw FormatException(message);
  return value;
}

int? _optionalInt(TextEditingController controller, String message) {
  final text = controller.text.trim();
  if (text.isEmpty) return null;
  final value = int.tryParse(text);
  if (value == null) throw FormatException(message);
  return value;
}

double? _optionalDouble(TextEditingController controller, String message) {
  final text = controller.text.trim();
  if (text.isEmpty) return null;
  final value = double.tryParse(text);
  if (value == null) throw FormatException(message);
  return value;
}

String _friendlyError(Object error) {
  if (error is ArgumentError) {
    return error.message?.toString() ?? 'The entered value is outside range.';
  }
  if (error is FormatException) {
    return error.message;
  }
  return error.toString();
}

String? _emptyToNull(String value) {
  final text = value.trim();
  return text.isEmpty ? null : text;
}

String _formatMinutes(int minutes) {
  final hours = minutes ~/ 60;
  final remaining = minutes % 60;
  if (hours == 0) return '${remaining}m';
  if (remaining == 0) return '${hours}h';
  return '${hours}h ${remaining}m';
}

String _formatNullable(double? value, String unit) {
  if (value == null) return 'Not logged';
  final display = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
  return '$display $unit';
}

String _sleepQualityLabel(SleepQuality quality) {
  return switch (quality) {
    SleepQuality.poor => 'Poor',
    SleepQuality.average => 'Average',
    SleepQuality.good => 'Good',
    SleepQuality.excellent => 'Excellent',
  };
}

String _smokingSignalLabel(SmokingReductionSignal signal) {
  return switch (signal) {
    SmokingReductionSignal.noPreviousData => 'No previous data',
    SmokingReductionSignal.lower => 'Lower',
    SmokingReductionSignal.same => 'Same',
    SmokingReductionSignal.higher => 'Higher',
  };
}

String _metricLabel(HealthMetricType type) {
  return switch (type) {
    HealthMetricType.heartRate => 'Heart rate',
    HealthMetricType.restingHeartRate => 'Resting heart rate',
    HealthMetricType.spo2 => 'SpO2',
    HealthMetricType.stress => 'Stress',
    HealthMetricType.hrv => 'HRV',
    _ => type.name,
  };
}

String _unitForMetric(HealthMetricType type) {
  return switch (type) {
    HealthMetricType.heartRate => 'bpm',
    HealthMetricType.restingHeartRate => 'bpm',
    HealthMetricType.spo2 => '%',
    HealthMetricType.stress => 'score',
    HealthMetricType.hrv => 'ms',
    _ => 'value',
  };
}
