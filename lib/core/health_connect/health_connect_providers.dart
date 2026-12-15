import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/dependency_providers.dart';
import '../health_engine/providers/health_engine_providers.dart';
import 'health_connect_models.dart';

final healthConnectControllerProvider = Provider<HealthConnectController>(
  HealthConnectController.new,
);

final class HealthConnectController {
  const HealthConnectController(this.ref);

  final Ref ref;

  Future<void> setEnabled(bool enabled) async {
    final result = await ref
        .read(healthConnectSyncServiceProvider)
        .setEnabled(enabled);
    result.when(
      success: (_) {},
      failure: (failure) => throw StateError(failure.message),
    );
    _refresh();
  }

  Future<void> syncNow() async {
    final result = await ref.read(healthConnectSyncServiceProvider).sync();
    result.when(
      success: (_) {},
      failure: (failure) => throw StateError(failure.message),
    );
    _refresh();
  }

  Future<void> installOrUpdate() async {
    final result = await ref
        .read(healthConnectSyncServiceProvider)
        .installOrUpdate();
    result.when(
      success: (_) {},
      failure: (failure) => throw StateError(failure.message),
    );
    _refresh();
  }

  void _refresh() {
    ref.invalidate(healthConnectStatusProvider);
    ref.invalidate(healthSummaryProvider);
    ref.read(healthChangeTokenProvider.notifier).state++;
  }
}

String healthConnectAvailabilityLabel(HealthConnectAvailability availability) {
  return switch (availability) {
    HealthConnectAvailability.available => 'Available',
    HealthConnectAvailability.updateRequired => 'Update required',
    HealthConnectAvailability.unavailable => 'Not available',
    HealthConnectAvailability.unsupportedPlatform => 'Android only',
  };
}
