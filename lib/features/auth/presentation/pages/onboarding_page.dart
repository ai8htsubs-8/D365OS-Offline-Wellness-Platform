import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';

final class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

final class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;
  bool _saving = false;

  static const List<_OnboardingStep> _steps = <_OnboardingStep>[
    _OnboardingStep(
      icon: Icons.lock_outline,
      title: 'Privacy-first foundation',
      body:
          'Your discipline system starts locally. D365OS keeps your setup private and avoids cloud dependencies.',
    ),
    _OnboardingStep(
      icon: Icons.storage_outlined,
      title: 'Offline storage',
      body:
          'Core data lives on this device with a local SQLite database and local backup foundations.',
    ),
    _OnboardingStep(
      icon: Icons.task_alt_outlined,
      title: 'Daily discipline philosophy',
      body:
          'The 365-day journey is structured around consistent action, recovery, grooming, and personal standards.',
    ),
    _OnboardingStep(
      icon: Icons.trending_up_outlined,
      title: 'Progress tracking',
      body:
          'Progress, reports, and deeper trackers are prepared by the platform but stay outside this milestone.',
    ),
    _OnboardingStep(
      icon: Icons.watch_outlined,
      title: 'Smartwatch support later',
      body:
          'Wearable synchronization is planned for a later milestone. This release stays manual and offline-first.',
    ),
    _OnboardingStep(
      icon: Icons.backup_outlined,
      title: 'Local backups',
      body:
          'Backup records are designed for local ownership, without Firebase, ads, analytics, or cloud services.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_index < _steps.length - 1) {
      await _controller.nextPage(
        duration: AppDurations.normal,
        curve: Curves.easeOut,
      );
      return;
    }
    setState(() => _saving = true);
    await ref.read(appSetupRepositoryProvider).markOnboardingComplete();
    if (!mounted) {
      return;
    }
    context.go(AppRoute.pinSetup.path);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'D365OS',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemCount: _steps.length,
                  itemBuilder: (context, index) {
                    final step = _steps[index];
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(step.icon, size: 58, color: colors.primary),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              step.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              step.body,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(
                  _steps.length,
                  (index) => AnimatedContainer(
                    duration: AppDurations.fast,
                    width: index == _index ? 26 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: index == _index
                          ? colors.primary
                          : colors.outlineVariant,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _continue,
                  child: Text(
                    _index == _steps.length - 1 ? 'Start setup' : 'Next',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _OnboardingStep {
  const _OnboardingStep({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}
