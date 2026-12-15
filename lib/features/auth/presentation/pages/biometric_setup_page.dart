import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';

final class BiometricSetupPage extends ConsumerStatefulWidget {
  const BiometricSetupPage({super.key});

  @override
  ConsumerState<BiometricSetupPage> createState() => _BiometricSetupPageState();
}

final class _BiometricSetupPageState extends ConsumerState<BiometricSetupPage> {
  late final Future<bool> _supportFuture;
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _supportFuture = ref.read(biometricAuthServiceProvider).canAuthenticate();
  }

  Future<void> _enableBiometric() async {
    setState(() {
      _saving = true;
      _message = null;
    });
    final result = await ref
        .read(biometricAuthServiceProvider)
        .tryAuthenticate(reason: 'Enable biometric unlock for D365OS');
    await ref
        .read(appSetupRepositoryProvider)
        .saveBiometricEnabled(result.authenticated);
    if (!mounted) {
      return;
    }
    if (result.authenticated) {
      context.go(AppRoute.journeyStart.path);
      return;
    }
    setState(() {
      _saving = false;
      _message =
          'Biometric setup was not completed. PIN unlock remains active.';
    });
  }

  Future<void> _continueWithoutBiometric() async {
    setState(() => _saving = true);
    await ref.read(appSetupRepositoryProvider).saveBiometricEnabled(false);
    if (!mounted) {
      return;
    }
    context.go(AppRoute.journeyStart.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biometric unlock')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: FutureBuilder<bool>(
                future: _supportFuture,
                builder: (context, snapshot) {
                  final supported = snapshot.data ?? false;
                  final waiting =
                      snapshot.connectionState == ConnectionState.waiting;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Icon(
                        Icons.fingerprint,
                        size: 58,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Enable biometric unlock?',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        supported
                            ? 'Use supported device biometrics as a faster unlock method. Your PIN remains the recovery path.'
                            : 'Biometric unlock is unavailable on this device. Continue with PIN unlock.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (_message != null) ...<Widget>[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _message!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      if (supported)
                        FilledButton.icon(
                          onPressed: waiting || _saving
                              ? null
                              : _enableBiometric,
                          icon: const Icon(Icons.fingerprint),
                          label: const Text('Enable biometric unlock'),
                        ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton(
                        onPressed: waiting || _saving
                            ? null
                            : _continueWithoutBiometric,
                        child: Text(supported ? 'Skip for now' : 'Continue'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
