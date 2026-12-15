import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';

final class JourneyStartPage extends ConsumerStatefulWidget {
  const JourneyStartPage({super.key});

  @override
  ConsumerState<JourneyStartPage> createState() => _JourneyStartPageState();
}

final class _JourneyStartPageState extends ConsumerState<JourneyStartPage> {
  DateTime _selectedDate = DateTime.now();
  bool _seeding = false;
  String? _error;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _selectedDate = picked);
  }

  Future<void> _startJourney() async {
    setState(() {
      _seeding = true;
      _error = null;
    });
    try {
      await ref
          .read(appSetupRepositoryProvider)
          .completeInitialSetup(
            startDate: DateTime.utc(
              _selectedDate.year,
              _selectedDate.month,
              _selectedDate.day,
            ),
          );
      await ref.read(appSetupRepositoryProvider).markSessionAuthenticated();
      if (!mounted) {
        return;
      }
      context.go(AppRoute.profileSetup.path);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _seeding = false;
        _error = 'Initial setup could not be completed. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = DateFormat.yMMMMd().format(_selectedDate);
    return Scaffold(
      appBar: AppBar(title: const Text('Journey start')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Icon(
                    Icons.flag_outlined,
                    size: 58,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Choose Journey Start Date',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Day 1 begins on selected date.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  OutlinedButton.icon(
                    onPressed: _seeding ? null : _pickDate,
                    icon: const Icon(Icons.event_outlined),
                    label: Text(dateText),
                  ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton.icon(
                    onPressed: _seeding ? null : _startJourney,
                    icon: _seeding
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _seeding ? 'Preparing journey' : 'Start journey',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
