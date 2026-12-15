import '../../database/enums/database_enums.dart';
import '../../database/models/body_measurement_model.dart';
import '../../database/models/health_reading_model.dart';
import '../../database/models/model_helpers.dart';
import '../../database/models/sleep_log_model.dart';
import '../../database/models/water_log_model.dart';
import '../../database/repositories/app_settings_repository.dart';
import '../../database/repositories/body_measurement_repository.dart';
import '../../database/repositories/health_reading_repository.dart';
import '../../database/repositories/nutrition_log_repository.dart';
import '../../database/repositories/ritual_task_repository.dart';
import '../../database/repositories/sleep_log_repository.dart';
import '../../database/repositories/smoking_log_repository.dart';
import '../../database/repositories/step_log_repository.dart';
import '../../database/repositories/water_log_repository.dart';
import '../../database/models/smoking_log_model.dart';
import '../../database/models/step_log_model.dart';
import '../../health_connect/health_connect_models.dart';
import '../../health_connect/health_connect_sync_service.dart';
import '../calculators/health_completion_calculator.dart';
import '../models/health_summary.dart';
import '../validators/health_input_validator.dart';

typedef HealthDataChangedCallback = Future<void> Function(String localDate);

final class HealthEngineService {
  const HealthEngineService({
    required this.settingsRepository,
    required this.waterRepository,
    required this.sleepRepository,
    required this.stepRepository,
    required this.smokingRepository,
    required this.measurementRepository,
    required this.healthReadingRepository,
    required this.taskRepository,
    this.nutritionLogRepository,
    this.healthConnectSyncService,
    this.calculator = const HealthCompletionCalculator(),
    this.validator = const HealthInputValidator(),
    this.onHealthDataChanged,
  });

  final AppSettingsRepository settingsRepository;
  final WaterLogRepository waterRepository;
  final SleepLogRepository sleepRepository;
  final StepLogRepository stepRepository;
  final SmokingLogRepository smokingRepository;
  final BodyMeasurementRepository measurementRepository;
  final HealthReadingRepository healthReadingRepository;
  final RitualTaskRepository taskRepository;
  final NutritionLogRepository? nutritionLogRepository;
  final HealthConnectSyncService? healthConnectSyncService;
  final HealthCompletionCalculator calculator;
  final HealthInputValidator validator;
  final HealthDataChangedCallback? onHealthDataChanged;

  Future<HealthSummary> loadTodaySummary({DateTime? today}) {
    return loadSummary(localDate: _localDate(today ?? DateTime.now().toUtc()));
  }

  Future<HealthSummary> loadSummary({required String localDate}) async {
    final stepsTarget = await _intSetting('steps_target', 8000);
    final waterTarget = await _intSetting('water_target_ml', 3000);
    final sleepTarget = await _intSetting('sleep_target_minutes', 420);

    final waterLogs = await waterRepository.getByDate(localDate);
    final sleepLogs = await sleepRepository.getByDate(localDate);
    final stepLogs = await stepRepository.getByDate(localDate);
    final smokingLogs = await smokingRepository.getByDate(localDate);
    final nutritionLogs =
        await nutritionLogRepository?.getByDate(localDate) ?? const [];
    final latestMeasurement = await _latestMeasurement(localDate);
    final latestVitals = await _latestVitals(localDate);
    final healthConnect =
        await healthConnectSyncService?.dailySnapshot(localDate) ??
        const HealthConnectDailySnapshot();

    final waterMl = waterLogs.fold<int>(
      0,
      (sum, item) => sum + ((item.values['amount_ml'] as num?)?.toInt() ?? 0),
    );
    final sleepMinutes = sleepLogs.isNotEmpty
        ? sleepLogs.fold<int>(
            0,
            (sum, item) =>
                sum + ((item.values['duration_minutes'] as num?)?.toInt() ?? 0),
          )
        : healthConnect.sleepMinutes;
    final sleepQuality = _latestSleepQuality(sleepLogs);
    final steps = stepLogs.isNotEmpty
        ? stepLogs.fold<int>(0, (sum, item) => sum + item.steps)
        : healthConnect.steps;
    final distanceKm = stepLogs.isNotEmpty
        ? stepLogs.fold<double>(0, (sum, item) => sum + item.distanceKm)
        : healthConnect.distanceMeters / 1000;
    final caloriesBurned = stepLogs.isNotEmpty
        ? stepLogs.fold<double>(0, (sum, item) => sum + item.caloriesBurned)
        : healthConnect.caloriesKcal;
    final cigaretteCount = smokingLogs.fold<int>(
      0,
      (sum, item) => sum + item.cigaretteCount,
    );
    final nutritionCalories = nutritionLogs.fold<double>(
      0,
      (sum, item) =>
          sum + (((item.values['calories'] as num?) ?? 0).toDouble()),
    );
    final nutritionProtein = nutritionLogs.fold<double>(
      0,
      (sum, item) =>
          sum + (((item.values['protein_g'] as num?) ?? 0).toDouble()),
    );
    final nutritionCarbs = nutritionLogs.fold<double>(
      0,
      (sum, item) => sum + (((item.values['carbs_g'] as num?) ?? 0).toDouble()),
    );
    final nutritionFat = nutritionLogs.fold<double>(
      0,
      (sum, item) => sum + (((item.values['fat_g'] as num?) ?? 0).toDouble()),
    );
    final smokingTracked = smokingLogs.isNotEmpty;
    final previousSmokingCount = await _previousSmokingCount(localDate);

    final movementCompletion = calculator.completion(steps, stepsTarget);
    final hydrationCompletion = calculator.completion(waterMl, waterTarget);
    final sleepCompletion = calculator.completion(sleepMinutes, sleepTarget);
    final nutritionCompletion = await _nutritionCompletion(
      calories: nutritionCalories,
      proteinG: nutritionProtein,
    );
    final signal = calculator.smokingSignal(
      previous: previousSmokingCount,
      current: smokingTracked ? cigaretteCount : null,
    );
    final baseOverall = calculator.overall(
      movement: movementCompletion,
      hydration: hydrationCompletion,
      sleep: sleepCompletion,
      smokingTracked: smokingTracked,
    );

    return HealthSummary(
      localDate: localDate,
      steps: steps,
      stepsTarget: stepsTarget,
      stepsCompletionPercent: movementCompletion,
      distanceKm: distanceKm,
      caloriesBurned: caloriesBurned,
      waterMl: waterMl,
      waterTargetMl: waterTarget,
      waterCompletionPercent: hydrationCompletion,
      sleepMinutes: sleepMinutes,
      sleepTargetMinutes: sleepTarget,
      sleepCompletionPercent: sleepCompletion,
      sleepQuality: sleepQuality,
      cigaretteCount: cigaretteCount,
      smokingTracked: smokingTracked,
      smokingReductionSignal: signal,
      weightKg: _doubleValue(latestMeasurement, 'weight_kg'),
      waistIn: _doubleValue(latestMeasurement, 'waist_in'),
      chestIn: _doubleValue(latestMeasurement, 'chest_in'),
      bicepsIn: _doubleValue(latestMeasurement, 'biceps_in'),
      neckIn: _doubleValue(latestMeasurement, 'neck_in'),
      bodyFatPercent: _doubleValue(latestMeasurement, 'body_fat_percent'),
      latestHeartRate:
          latestVitals[HealthMetricType.heartRate] ??
          healthConnect.heartRateBpm,
      latestRestingHeartRate:
          latestVitals[HealthMetricType.restingHeartRate] ??
          healthConnect.restingHeartRateBpm,
      latestSpo2:
          latestVitals[HealthMetricType.spo2] ?? healthConnect.spo2Percent,
      latestStress: latestVitals[HealthMetricType.stress],
      latestHrv:
          latestVitals[HealthMetricType.hrv] ?? healthConnect.hrvMilliseconds,
      nutritionCalories: nutritionCalories,
      nutritionProteinG: nutritionProtein,
      nutritionCarbsG: nutritionCarbs,
      nutritionFatG: nutritionFat,
      nutritionCompletionPercent: nutritionCompletion,
      movementFromHealthConnect:
          stepLogs.isEmpty &&
          (healthConnect.steps > 0 ||
              healthConnect.distanceMeters > 0 ||
              healthConnect.caloriesKcal > 0),
      sleepFromHealthConnect:
          sleepLogs.isEmpty && healthConnect.sleepMinutes > 0,
      vitalsFromHealthConnect:
          (latestVitals[HealthMetricType.heartRate] == null &&
              healthConnect.heartRateBpm != null) ||
          (latestVitals[HealthMetricType.restingHeartRate] == null &&
              healthConnect.restingHeartRateBpm != null) ||
          (latestVitals[HealthMetricType.spo2] == null &&
              healthConnect.spo2Percent != null) ||
          (latestVitals[HealthMetricType.hrv] == null &&
              healthConnect.hrvMilliseconds != null),
      healthConnectWorkoutCount: healthConnect.workoutCount,
      overallHealthCompletionPercent: nutritionLogs.isEmpty
          ? baseOverall
          : ((baseOverall * 4) + nutritionCompletion) / 5,
      warnings: _warnings(
        hydration: hydrationCompletion,
        sleep: sleepCompletion,
        movement: movementCompletion,
        smokingSignal: signal,
      ),
      recommendations: _recommendations(
        hydration: hydrationCompletion,
        sleep: sleepCompletion,
        movement: movementCompletion,
        smokingTracked: smokingTracked,
      ),
    );
  }

  Future<WaterLogModel> saveManualWaterEntry({
    required String localDate,
    required int amountMl,
    required DateTime loggedAt,
  }) async {
    validator.waterAmount(amountMl);
    final now = utcNowIso();
    final created = await waterRepository.create(
      WaterLogModel(<String, Object?>{
        'log_date': localDate,
        'amount_ml': amountMl,
        'logged_at': loggedAt.toUtc().toIso8601String(),
        'created_at': now,
        'updated_at': now,
      }),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.water},
      titleNeedles: const <String>['water', 'hydration'],
      actualValue: summary.waterMl.toDouble(),
      actualUnit: 'ml',
    );
    await _notifyHealthDataChanged(localDate);
    return created;
  }

  Future<SleepLogModel> saveManualSleepEntry({
    required String localDate,
    required int durationMinutes,
    required SleepQuality quality,
    DateTime? sleepStart,
    DateTime? sleepEnd,
    String? notes,
  }) async {
    validator.sleep(durationMinutes: durationMinutes, quality: quality);
    final now = utcNowIso();
    final created = await sleepRepository.create(
      SleepLogModel(<String, Object?>{
        'sleep_date': localDate,
        'sleep_start': sleepStart?.toUtc().toIso8601String(),
        'sleep_end': sleepEnd?.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'sleep_quality': _sleepQualityScore(quality),
        'source': DataSource.manual.name,
        'notes': notes,
        'created_at': now,
        'updated_at': now,
      }),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.sleep},
      titleNeedles: const <String>['sleep'],
      actualValue: summary.sleepMinutes.toDouble(),
      actualUnit: 'minutes',
    );
    await _notifyHealthDataChanged(localDate);
    return created;
  }

  Future<StepLogModel> saveManualStepEntry({
    required String localDate,
    required int steps,
    required double distanceKm,
    required double caloriesBurned,
  }) async {
    validator.steps(
      steps: steps,
      distanceKm: distanceKm,
      caloriesBurned: caloriesBurned,
    );
    final created = await stepRepository.create(
      StepLogModel.create(
        logDate: localDate,
        steps: steps,
        distanceKm: distanceKm,
        caloriesBurned: caloriesBurned,
        source: DataSource.manual,
      ),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.movement},
      titleNeedles: const <String>['step', 'walk', 'movement'],
      actualValue: summary.steps.toDouble(),
      actualUnit: 'steps',
    );
    await _notifyHealthDataChanged(localDate);
    return created;
  }

  Future<SmokingLogModel> saveSmokingLog({
    required String localDate,
    required int cigaretteCount,
    int? cravingLevel,
    String? triggerNotes,
  }) async {
    validator.smoking(
      cigaretteCount: cigaretteCount,
      cravingLevel: cravingLevel,
    );
    final created = await smokingRepository.create(
      SmokingLogModel.create(
        logDate: localDate,
        cigaretteCount: cigaretteCount,
        cravingLevel: cravingLevel,
        triggerNotes: triggerNotes,
      ),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.smoking},
      titleNeedles: const <String>['smoking', 'cigarette'],
      actualValue: summary.cigaretteCount.toDouble(),
      actualUnit: 'cigarettes',
    );
    await _notifyHealthDataChanged(localDate);
    return created;
  }

  Future<BodyMeasurementModel> saveBodyMeasurement({
    required String localDate,
    double? weightKg,
    double? waistIn,
    double? chestIn,
    double? bicepsIn,
    double? neckIn,
    double? bodyFatPercent,
    String? notes,
  }) async {
    validator.measurement(
      weightKg: weightKg,
      waistIn: waistIn,
      chestIn: chestIn,
      bicepsIn: bicepsIn,
      neckIn: neckIn,
      bodyFatPercent: bodyFatPercent,
    );
    final now = utcNowIso();
    final created = await measurementRepository.create(
      BodyMeasurementModel(<String, Object?>{
        'measurement_date': localDate,
        'weight_kg': weightKg,
        'waist_in': waistIn,
        'chest_in': chestIn,
        'biceps_in': bicepsIn,
        'neck_in': neckIn,
        'body_fat_percent': bodyFatPercent,
        'notes': notes,
        'created_at': now,
        'updated_at': now,
      }),
    );
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.measurement},
      titleNeedles: const <String>['measurement', 'weight'],
      actualValue:
          weightKg ??
          waistIn ??
          chestIn ??
          bicepsIn ??
          neckIn ??
          bodyFatPercent ??
          0,
      actualUnit: weightKg != null ? 'kg' : 'value',
    );
    await _notifyHealthDataChanged(localDate);
    return created;
  }

  Future<HealthReadingModel> saveHealthReading({
    required String localDate,
    required HealthMetricType metricType,
    required double value,
    required String unit,
    String? notes,
    String? readingTime,
  }) async {
    validator.healthReading(metricType: metricType, value: value);
    final now = utcNowIso();
    final created = await healthReadingRepository.create(
      HealthReadingModel(<String, Object?>{
        'reading_date': localDate,
        'reading_time': readingTime,
        'metric_type': metricType.name,
        'metric_value': value,
        'metric_unit': unit,
        'source': DataSource.manual.name,
        'notes': notes,
        'created_at': now,
        'updated_at': now,
      }),
    );
    await _notifyHealthDataChanged(localDate);
    return created;
  }

  Future<WaterLogModel> updateWaterEntry({
    required int id,
    required String localDate,
    required int amountMl,
    required DateTime loggedAt,
  }) async {
    validator.waterAmount(amountMl);
    final existing = await waterRepository.getById(id, includeDeleted: true);
    if (existing == null) {
      throw ArgumentError('Water entry not found');
    }
    final updated = await waterRepository.update(
      existing.copyWith(<String, Object?>{
        'log_date': localDate,
        'amount_ml': amountMl,
        'logged_at': loggedAt.toUtc().toIso8601String(),
        'updated_at': utcNowIso(),
      }),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.water},
      titleNeedles: const <String>['water', 'hydration'],
      actualValue: summary.waterMl.toDouble(),
      actualUnit: 'ml',
    );
    await _notifyHealthDataChanged(localDate);
    return updated;
  }

  Future<SleepLogModel> updateSleepEntry({
    required int id,
    required String localDate,
    required int durationMinutes,
    required SleepQuality quality,
    DateTime? sleepStart,
    DateTime? sleepEnd,
    String? notes,
  }) async {
    validator.sleep(durationMinutes: durationMinutes, quality: quality);
    final existing = await sleepRepository.getById(id, includeDeleted: true);
    if (existing == null) {
      throw ArgumentError('Sleep entry not found');
    }
    final updated = await sleepRepository.update(
      existing.copyWith(<String, Object?>{
        'sleep_date': localDate,
        'sleep_start': sleepStart?.toUtc().toIso8601String(),
        'sleep_end': sleepEnd?.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'sleep_quality': _sleepQualityScore(quality),
        'source': DataSource.manual.name,
        'notes': notes,
        'updated_at': utcNowIso(),
      }),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.sleep},
      titleNeedles: const <String>['sleep'],
      actualValue: summary.sleepMinutes.toDouble(),
      actualUnit: 'minutes',
    );
    await _notifyHealthDataChanged(localDate);
    return updated;
  }

  Future<StepLogModel> updateStepEntry({
    required int id,
    required String localDate,
    required int steps,
    required double distanceKm,
    required double caloriesBurned,
  }) async {
    validator.steps(
      steps: steps,
      distanceKm: distanceKm,
      caloriesBurned: caloriesBurned,
    );
    final existing = await stepRepository.getById(id, includeDeleted: true);
    if (existing == null) {
      throw ArgumentError('Step entry not found');
    }
    final updated = await stepRepository.update(
      existing.copyWith(
        steps: steps,
        distanceKm: distanceKm,
        caloriesBurned: caloriesBurned,
        updatedAt: utcNowIso(),
      ),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.movement},
      titleNeedles: const <String>['step', 'walk', 'movement'],
      actualValue: summary.steps.toDouble(),
      actualUnit: 'steps',
    );
    await _notifyHealthDataChanged(localDate);
    return updated;
  }

  Future<SmokingLogModel> updateSmokingLog({
    required int id,
    required String localDate,
    required int cigaretteCount,
    int? cravingLevel,
    String? triggerNotes,
  }) async {
    validator.smoking(
      cigaretteCount: cigaretteCount,
      cravingLevel: cravingLevel,
    );
    final existing = await smokingRepository.getById(id, includeDeleted: true);
    if (existing == null) {
      throw ArgumentError('Smoking entry not found');
    }
    final updated = await smokingRepository.update(
      existing.copyWith(
        cigaretteCount: cigaretteCount,
        cravingLevel: cravingLevel,
        triggerNotes: triggerNotes,
        updatedAt: utcNowIso(),
      ),
    );
    final summary = await loadSummary(localDate: localDate);
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.smoking},
      titleNeedles: const <String>['smoking', 'cigarette'],
      actualValue: summary.cigaretteCount.toDouble(),
      actualUnit: 'cigarettes',
    );
    await _notifyHealthDataChanged(localDate);
    return updated;
  }

  Future<BodyMeasurementModel> updateBodyMeasurement({
    required int id,
    required String localDate,
    double? weightKg,
    double? waistIn,
    double? chestIn,
    double? bicepsIn,
    double? neckIn,
    double? bodyFatPercent,
    String? notes,
  }) async {
    validator.measurement(
      weightKg: weightKg,
      waistIn: waistIn,
      chestIn: chestIn,
      bicepsIn: bicepsIn,
      neckIn: neckIn,
      bodyFatPercent: bodyFatPercent,
    );
    final existing = await measurementRepository.getById(
      id,
      includeDeleted: true,
    );
    if (existing == null) {
      throw ArgumentError('Body measurement not found');
    }
    final updated = await measurementRepository.update(
      existing.copyWith(<String, Object?>{
        'measurement_date': localDate,
        'weight_kg': weightKg,
        'waist_in': waistIn,
        'chest_in': chestIn,
        'biceps_in': bicepsIn,
        'neck_in': neckIn,
        'body_fat_percent': bodyFatPercent,
        'notes': notes,
        'updated_at': utcNowIso(),
      }),
    );
    await _updateTaskActualValue(
      localDate: localDate,
      categories: const <TaskCategory>{TaskCategory.measurement},
      titleNeedles: const <String>['measurement', 'weight'],
      actualValue:
          weightKg ??
          waistIn ??
          chestIn ??
          bicepsIn ??
          neckIn ??
          bodyFatPercent ??
          0,
      actualUnit: weightKg != null ? 'kg' : 'value',
    );
    await _notifyHealthDataChanged(localDate);
    return updated;
  }

  Future<HealthReadingModel> updateHealthReading({
    required int id,
    required String localDate,
    required HealthMetricType metricType,
    required double value,
    required String unit,
    String? notes,
    String? readingTime,
  }) async {
    validator.healthReading(metricType: metricType, value: value);
    final existing = await healthReadingRepository.getById(
      id,
      includeDeleted: true,
    );
    if (existing == null) {
      throw ArgumentError('Health reading not found');
    }
    final updated = await healthReadingRepository.update(
      existing.copyWith(<String, Object?>{
        'reading_date': localDate,
        'reading_time': readingTime,
        'metric_type': metricType.name,
        'metric_value': value,
        'metric_unit': unit,
        'source': DataSource.manual.name,
        'notes': notes,
        'updated_at': utcNowIso(),
      }),
    );
    await _notifyHealthDataChanged(localDate);
    return updated;
  }

  Future<int> _intSetting(String key, int fallback) async {
    return int.tryParse(await settingsRepository.getValue(key) ?? '') ??
        fallback;
  }

  Future<double> _doubleSetting(String key, double fallback) async {
    return double.tryParse(await settingsRepository.getValue(key) ?? '') ??
        fallback;
  }

  Future<double> _nutritionCompletion({
    required double calories,
    required double proteinG,
  }) async {
    final calorieTarget = await _doubleSetting(
      'nutrition_target_calories',
      2200,
    );
    final proteinTarget = await _doubleSetting(
      'nutrition_target_protein_g',
      120,
    );
    final calorieCompletion = calculator.completion(calories, calorieTarget);
    final proteinCompletion = calculator.completion(proteinG, proteinTarget);
    return ((calorieCompletion * 0.35) + (proteinCompletion * 0.65))
        .clamp(0, 1)
        .toDouble();
  }

  Future<BodyMeasurementModel?> _latestMeasurement(String localDate) async {
    final all = await measurementRepository.list();
    final eligible =
        all.where((item) {
          final date = item.values['measurement_date'] as String?;
          return date != null && date.compareTo(localDate) <= 0;
        }).toList()..sort((left, right) {
          final dateCompare = (left.values['measurement_date'] as String)
              .compareTo(right.values['measurement_date'] as String);
          if (dateCompare != 0) {
            return dateCompare;
          }
          return ((left.values['id'] as int?) ?? 0).compareTo(
            (right.values['id'] as int?) ?? 0,
          );
        });
    return eligible.isEmpty ? null : eligible.last;
  }

  Future<Map<HealthMetricType, double>> _latestVitals(String localDate) async {
    final all = await healthReadingRepository.list();
    final eligible =
        all.where((item) {
          final date = item.values['reading_date'] as String?;
          return date != null && date.compareTo(localDate) <= 0;
        }).toList()..sort((left, right) {
          final dateCompare = (left.values['reading_date'] as String).compareTo(
            right.values['reading_date'] as String,
          );
          if (dateCompare != 0) {
            return dateCompare;
          }
          return ((left.values['id'] as int?) ?? 0).compareTo(
            (right.values['id'] as int?) ?? 0,
          );
        });
    final latest = <HealthMetricType, double>{};
    for (final item in eligible) {
      final metric = enumFromName(
        HealthMetricType.values,
        item.values['metric_type'] as String? ?? '',
        HealthMetricType.custom,
      );
      latest[metric] = (item.values['metric_value'] as num).toDouble();
    }
    return latest;
  }

  SleepQuality? _latestSleepQuality(List<SleepLogModel> logs) {
    if (logs.isEmpty) {
      return null;
    }
    final score = (logs.last.values['sleep_quality'] as num?)?.toInt() ?? 0;
    return switch (score) {
      1 => SleepQuality.poor,
      2 => SleepQuality.average,
      3 => SleepQuality.good,
      4 => SleepQuality.excellent,
      _ => null,
    };
  }

  int _sleepQualityScore(SleepQuality quality) {
    return switch (quality) {
      SleepQuality.poor => 1,
      SleepQuality.average => 2,
      SleepQuality.good => 3,
      SleepQuality.excellent => 4,
    };
  }

  Future<int?> _previousSmokingCount(String localDate) async {
    final all = await smokingRepository.list();
    final previousDates =
        all
            .where((item) => item.logDate.compareTo(localDate) < 0)
            .map((item) => item.logDate)
            .toSet()
            .toList()
          ..sort();
    if (previousDates.isEmpty) {
      return null;
    }
    final previousDate = previousDates.last;
    return all
        .where((item) => item.logDate == previousDate)
        .fold<int>(0, (sum, item) => sum + item.cigaretteCount);
  }

  double? _doubleValue(BodyMeasurementModel? model, String key) {
    final value = model?.values[key];
    return (value as num?)?.toDouble();
  }

  List<String> _warnings({
    required double hydration,
    required double sleep,
    required double movement,
    required SmokingReductionSignal smokingSignal,
  }) {
    final warnings = <String>[];
    if (hydration < 0.5) {
      warnings.add('Hydration is below half of today\'s target.');
    }
    if (sleep < 0.7) {
      warnings.add('Sleep is below the recovery target.');
    }
    if (movement < 0.5) {
      warnings.add('Movement is still below half of today\'s target.');
    }
    if (smokingSignal == SmokingReductionSignal.higher) {
      warnings.add(
        'Smoking count is higher than the previous logged day. Note the trigger and reset the next choice.',
      );
    }
    return List<String>.unmodifiable(warnings);
  }

  List<String> _recommendations({
    required double hydration,
    required double sleep,
    required double movement,
    required bool smokingTracked,
  }) {
    final recommendations = <String>[];
    if (hydration < 1) {
      recommendations.add('Add water before increasing intensity.');
    }
    if (movement < 1) {
      recommendations.add(
        'Add a short walk or manual step entry when complete.',
      );
    }
    if (sleep < 1) {
      recommendations.add('Protect tonight\'s wind-down window.');
    }
    if (!smokingTracked) {
      recommendations.add('Log smoking honestly if it happened today.');
    }
    return List<String>.unmodifiable(recommendations);
  }

  Future<void> _updateTaskActualValue({
    required String localDate,
    required Set<TaskCategory> categories,
    required List<String> titleNeedles,
    required double actualValue,
    required String actualUnit,
  }) async {
    final tasks = await taskRepository.getByDate(localDate);
    for (final task in tasks) {
      final title = task.title.toLowerCase();
      final matchesCategory = categories.contains(task.category);
      final matchesTitle = titleNeedles.any(title.contains);
      if (!matchesCategory && !matchesTitle) {
        continue;
      }
      await taskRepository.update(
        task.copyWith(actualValue: actualValue, actualUnit: actualUnit),
      );
    }
  }

  Future<void> _notifyHealthDataChanged(String localDate) async {
    final callback = onHealthDataChanged;
    if (callback != null) {
      await callback(localDate);
    }
  }

  String _localDate(DateTime value) {
    final utc = DateTime.utc(value.year, value.month, value.day);
    return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
  }
}
