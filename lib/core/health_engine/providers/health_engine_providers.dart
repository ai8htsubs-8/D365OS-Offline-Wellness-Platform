import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/dependency_providers.dart';
import '../../database/enums/database_enums.dart';
import '../../database/repositories/body_measurement_repository.dart';
import '../../database/repositories/health_reading_repository.dart';
import '../../database/repositories/nutrition_log_repository.dart';
import '../../database/repositories/sleep_log_repository.dart';
import '../../database/repositories/smoking_log_repository.dart';
import '../../database/repositories/step_log_repository.dart';
import '../../database/repositories/water_log_repository.dart';
import '../models/health_summary.dart';
import '../services/health_engine_service.dart';

typedef HealthEngineClock = DateTime Function();

final healthEngineClockProvider = Provider<HealthEngineClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final waterLogRepositoryProvider = Provider<WaterLogRepository>(
  (ref) => WaterLogRepository(ref.watch(appDatabaseProvider)),
);

final sleepLogRepositoryProvider = Provider<SleepLogRepository>(
  (ref) => SleepLogRepository(ref.watch(appDatabaseProvider)),
);

final stepLogRepositoryProvider = Provider<StepLogRepository>(
  (ref) => StepLogRepository(ref.watch(appDatabaseProvider)),
);

final smokingLogRepositoryProvider = Provider<SmokingLogRepository>(
  (ref) => SmokingLogRepository(ref.watch(appDatabaseProvider)),
);

final bodyMeasurementRepositoryProvider = Provider<BodyMeasurementRepository>(
  (ref) => BodyMeasurementRepository(ref.watch(appDatabaseProvider)),
);

final healthReadingRepositoryProvider = Provider<HealthReadingRepository>(
  (ref) => HealthReadingRepository(ref.watch(appDatabaseProvider)),
);

final healthNutritionLogRepositoryProvider = Provider<NutritionLogRepository>(
  (ref) => NutritionLogRepository(ref.watch(appDatabaseProvider)),
);

final healthChangeTokenProvider = StateProvider<int>((ref) => 0);

final healthEngineProvider = Provider<HealthEngineService>((ref) {
  return HealthEngineService(
    settingsRepository: ref.watch(appSettingsRepositoryProvider),
    waterRepository: ref.watch(waterLogRepositoryProvider),
    sleepRepository: ref.watch(sleepLogRepositoryProvider),
    stepRepository: ref.watch(stepLogRepositoryProvider),
    smokingRepository: ref.watch(smokingLogRepositoryProvider),
    measurementRepository: ref.watch(bodyMeasurementRepositoryProvider),
    healthReadingRepository: ref.watch(healthReadingRepositoryProvider),
    taskRepository: ref.watch(ritualTaskRepositoryProvider),
    nutritionLogRepository: ref.watch(healthNutritionLogRepositoryProvider),
    healthConnectSyncService: ref.watch(healthConnectSyncServiceProvider),
  );
});

final healthSummaryProvider = FutureProvider<HealthSummary>((ref) {
  final now = ref.watch(healthEngineClockProvider)();
  return ref.watch(healthEngineProvider).loadTodaySummary(today: now);
});

final waterTrackerControllerProvider = Provider<WaterTrackerController>(
  (ref) => WaterTrackerController(ref),
);

final sleepTrackerControllerProvider = Provider<SleepTrackerController>(
  (ref) => SleepTrackerController(ref),
);

final stepTrackerControllerProvider = Provider<StepTrackerController>(
  (ref) => StepTrackerController(ref),
);

final smokingTrackerControllerProvider = Provider<SmokingTrackerController>(
  (ref) => SmokingTrackerController(ref),
);

final measurementTrackerControllerProvider =
    Provider<MeasurementTrackerController>(
      (ref) => MeasurementTrackerController(ref),
    );

final vitalsTrackerControllerProvider = Provider<VitalsTrackerController>(
  (ref) => VitalsTrackerController(ref),
);

final class WaterTrackerController {
  const WaterTrackerController(this.ref);

  final Ref ref;

  Future<void> addWater(int amountMl) async {
    final now = ref.read(healthEngineClockProvider)();
    await ref
        .read(healthEngineProvider)
        .saveManualWaterEntry(
          localDate: _localDate(now),
          amountMl: amountMl,
          loggedAt: now,
        );
    _markHealthChanged(ref);
  }
}

final class SleepTrackerController {
  const SleepTrackerController(this.ref);

  final Ref ref;

  Future<void> save({
    required int durationMinutes,
    required SleepQuality quality,
  }) async {
    final now = ref.read(healthEngineClockProvider)();
    await ref
        .read(healthEngineProvider)
        .saveManualSleepEntry(
          localDate: _localDate(now),
          durationMinutes: durationMinutes,
          quality: quality,
        );
    _markHealthChanged(ref);
  }
}

final class StepTrackerController {
  const StepTrackerController(this.ref);

  final Ref ref;

  Future<void> save({
    required int steps,
    required double distanceKm,
    required double caloriesBurned,
  }) async {
    final now = ref.read(healthEngineClockProvider)();
    await ref
        .read(healthEngineProvider)
        .saveManualStepEntry(
          localDate: _localDate(now),
          steps: steps,
          distanceKm: distanceKm,
          caloriesBurned: caloriesBurned,
        );
    _markHealthChanged(ref);
  }
}

final class SmokingTrackerController {
  const SmokingTrackerController(this.ref);

  final Ref ref;

  Future<void> save({
    required int cigaretteCount,
    int? cravingLevel,
    String? triggerNotes,
  }) async {
    final now = ref.read(healthEngineClockProvider)();
    await ref
        .read(healthEngineProvider)
        .saveSmokingLog(
          localDate: _localDate(now),
          cigaretteCount: cigaretteCount,
          cravingLevel: cravingLevel,
          triggerNotes: triggerNotes,
        );
    _markHealthChanged(ref);
  }
}

final class MeasurementTrackerController {
  const MeasurementTrackerController(this.ref);

  final Ref ref;

  Future<void> save({
    double? weightKg,
    double? waistIn,
    double? chestIn,
    double? bicepsIn,
    double? neckIn,
    double? bodyFatPercent,
    String? notes,
  }) async {
    final now = ref.read(healthEngineClockProvider)();
    await ref
        .read(healthEngineProvider)
        .saveBodyMeasurement(
          localDate: _localDate(now),
          weightKg: weightKg,
          waistIn: waistIn,
          chestIn: chestIn,
          bicepsIn: bicepsIn,
          neckIn: neckIn,
          bodyFatPercent: bodyFatPercent,
          notes: notes,
        );
    _markHealthChanged(ref);
  }
}

final class VitalsTrackerController {
  const VitalsTrackerController(this.ref);

  final Ref ref;

  Future<void> save({
    required HealthMetricType metricType,
    required double value,
    required String unit,
    String? notes,
  }) async {
    final now = ref.read(healthEngineClockProvider)();
    await ref
        .read(healthEngineProvider)
        .saveHealthReading(
          localDate: _localDate(now),
          metricType: metricType,
          value: value,
          unit: unit,
          notes: notes,
        );
    _markHealthChanged(ref);
  }
}

String _localDate(DateTime value) {
  final utc = DateTime.utc(value.year, value.month, value.day);
  return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
}

void _markHealthChanged(Ref ref) {
  ref.invalidate(healthSummaryProvider);
  ref.read(healthChangeTokenProvider.notifier).state++;
}
