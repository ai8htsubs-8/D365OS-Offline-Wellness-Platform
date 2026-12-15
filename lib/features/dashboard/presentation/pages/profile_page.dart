import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/profile/models/profile_models.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';
import 'secondary_pages.dart';

final class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DashboardFeaturePage(
      title: 'Personal profile',
      child: ref
          .watch(userProfileProvider)
          .when(
            data: (profile) => profile == null
                ? const _ProfileMessage(
                    message: 'Profile is not available yet.',
                  )
                : _ProfileEditor(profile: profile),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _ProfileMessage(message: error.toString()),
          ),
    );
  }
}

final class ProfileSetupPage extends ConsumerWidget {
  const ProfileSetupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DashboardFeaturePage(
      title: 'Set up your profile',
      child: ref
          .watch(userProfileProvider)
          .when(
            data: (profile) => profile == null
                ? const _ProfileMessage(
                    message: 'Profile is not available yet.',
                  )
                : _ProfileEditor(profile: profile, setup: true),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _ProfileMessage(message: error.toString()),
          ),
    );
  }
}

final class _ProfileEditor extends ConsumerStatefulWidget {
  const _ProfileEditor({required this.profile, this.setup = false});
  final UserProfile profile;
  final bool setup;

  @override
  ConsumerState<_ProfileEditor> createState() => _ProfileEditorState();
}

final class _ProfileEditorState extends ConsumerState<_ProfileEditor> {
  late UserProfile _profile;
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _nameController = TextEditingController(text: _profile.preferredName);
    _addressController = TextEditingController(text: _profile.preferredAddress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save({required bool complete}) async {
    final next = _profile.copyWith(
      preferredName: _nameController.text.trim(),
      preferredAddress: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      profileComplete: complete,
    );
    try {
      final saved = complete
          ? await ref.read(profileSetupCoordinatorProvider).save(next)
          : await ref.read(profileSetupCoordinatorProvider).saveProgress(next);
      if (!mounted) return;
      setState(() => _profile = saved);
      ref.invalidate(userProfileProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved locally on this device.')),
      );
      if (complete && widget.setup) context.go(AppRoute.shell.path);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _toggleHealth(HealthModule module, bool enabled) {
    final modules = {..._profile.healthModules};
    enabled ? modules.add(module) : modules.remove(module);
    setState(() => _profile = _profile.copyWith(healthModules: modules));
  }

  void _toggleAppearance(AppearanceModule module, bool enabled) {
    final modules = {..._profile.appearanceModules};
    enabled ? modules.add(module) : modules.remove(module);
    setState(() => _profile = _profile.copyWith(appearanceModules: modules));
  }

  @override
  Widget build(BuildContext context) {
    final missing = _profile.completion.missingFields;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (!widget.setup && !_profile.profileComplete)
                Card(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.tune_outlined),
                    title: const Text(
                      'Complete your profile for better personalization',
                    ),
                    subtitle: Text(
                      missing.isEmpty
                          ? 'A few optional details remain.'
                          : missing.join(', '),
                    ),
                  ),
                ),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Preferred name *',
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'How should D365OS address you?',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<PrimaryGoal>(
                initialValue: _profile.primaryGoal,
                decoration: const InputDecoration(labelText: 'Primary goal *'),
                items: PrimaryGoal.values
                    .map(
                      (goal) => DropdownMenuItem(
                        value: goal,
                        child: Text(_label(goal.name)),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (goal) => setState(
                  () => _profile = _profile.copyWith(primaryGoal: goal),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<UnitSystem>(
                segments: const <ButtonSegment<UnitSystem>>[
                  ButtonSegment(
                    value: UnitSystem.metric,
                    label: Text('Metric'),
                  ),
                  ButtonSegment(
                    value: UnitSystem.imperial,
                    label: Text('Imperial'),
                  ),
                ],
                selected: <UnitSystem>{_profile.unitSystem},
                onSelectionChanged: (selection) => setState(
                  () =>
                      _profile = _profile.copyWith(unitSystem: selection.first),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<NutritionPreference>(
                initialValue: _profile.nutritionPreference,
                decoration: const InputDecoration(
                  labelText: 'Nutrition preference',
                ),
                items: NutritionPreference.values
                    .map(
                      (preference) => DropdownMenuItem(
                        value: preference,
                        child: Text(_label(preference.name)),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (preference) => setState(
                  () => _profile = _profile.copyWith(
                    nutritionPreference: preference,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ExerciseEnvironment>(
                initialValue: _profile.exerciseEnvironment,
                decoration: const InputDecoration(
                  labelText: 'Exercise environment',
                ),
                items: ExerciseEnvironment.values
                    .map(
                      (environment) => DropdownMenuItem(
                        value: environment,
                        child: Text(_label(environment.name)),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (environment) => setState(
                  () => _profile = _profile.copyWith(
                    exerciseEnvironment: environment,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Health modules',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...HealthModule.values.map(
                (module) => SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_label(module.name)),
                  value: _profile.healthModules.contains(module),
                  onChanged: (value) => _toggleHealth(module, value),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Appearance modules',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...AppearanceModule.values.map(
                (module) => SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_label(module.name)),
                  value: _profile.appearanceModules.contains(module),
                  onChanged: (value) => _toggleAppearance(module, value),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Local notifications'),
                subtitle: const Text(
                  'Reminder scheduling remains on this device.',
                ),
                value: _profile.notificationsEnabled,
                onChanged: (value) => setState(
                  () =>
                      _profile = _profile.copyWith(notificationsEnabled: value),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  OutlinedButton.icon(
                    onPressed: () => _save(complete: false),
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save progress'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: () => _save(complete: true),
                    icon: const Icon(Icons.check),
                    label: Text(
                      widget.setup ? 'Start D365OS' : 'Complete profile',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Text(message));
}

String _label(String value) {
  final spaced = value.replaceAllMapped(
    RegExp(r'([a-z])([A-Z])'),
    (m) => '${m[1]} ${m[2]}',
  );
  return spaced[0].toUpperCase() + spaced.substring(1);
}
