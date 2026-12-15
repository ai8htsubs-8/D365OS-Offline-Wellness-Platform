import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/dependency_providers.dart';
import '../../../../core/router/app_route.dart';
import '../../../../core/theme/app_theme.dart';

final class PinVerifyPage extends ConsumerStatefulWidget {
  const PinVerifyPage({super.key});

  @override
  ConsumerState<PinVerifyPage> createState() => _PinVerifyPageState();
}

final class _PinVerifyPageState extends ConsumerState<PinVerifyPage> {
  final TextEditingController _pinController = TextEditingController();
  bool _checking = false;
  bool _biometricEnabled = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadBiometricState());
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _loadBiometricState() async {
    final enabled = await ref
        .read(appSetupRepositoryProvider)
        .isBiometricEnabled();
    if (!mounted) {
      return;
    }
    setState(() => _biometricEnabled = enabled);
  }

  Future<void> _verifyPin() async {
    if (!RegExp(r'^\d{6}$').hasMatch(_pinController.text)) {
      setState(() => _error = 'Enter your 6-digit PIN');
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    final verified = await ref
        .read(pinAuthServiceProvider)
        .verifyPin(_pinController.text);
    if (!mounted) {
      return;
    }
    if (verified) {
      await ref.read(appSetupRepositoryProvider).markSessionAuthenticated();
      if (!mounted) {
        return;
      }
      context.go(AppRoute.shell.path);
      return;
    }
    setState(() {
      _checking = false;
      _error = 'PIN verification failed';
    });
  }

  Future<void> _tryBiometric() async {
    setState(() {
      _checking = true;
      _error = null;
    });
    final result = await ref
        .read(biometricAuthServiceProvider)
        .tryAuthenticate(reason: 'Unlock D365OS');
    if (!mounted) {
      return;
    }
    if (result.authenticated) {
      await ref.read(appSetupRepositoryProvider).markSessionAuthenticated();
      if (!mounted) {
        return;
      }
      context.go(AppRoute.shell.path);
      return;
    }
    setState(() {
      _checking = false;
      _error = result.supported
          ? 'Biometric unlock was not completed'
          : 'Biometric unlock is unavailable. Use PIN.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unlock D365OS')),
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
                    Icons.lock_open_outlined,
                    size: 52,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'PIN required',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Verify your PIN before entering the application shell.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  TextField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'PIN',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _checking ? null : _verifyPin(),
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
                    onPressed: _checking ? null : _verifyPin,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Unlock'),
                  ),
                  if (_biometricEnabled) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: _checking ? null : _tryBiometric,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Use biometric unlock'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
