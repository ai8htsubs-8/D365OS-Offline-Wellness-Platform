import '../../database/enums/database_enums.dart';
import '../models/health_summary.dart';

final class HealthInputValidator {
  const HealthInputValidator();

  void waterAmount(int amountMl) {
    _intRange('Water amount', amountMl, min: 1, max: 3000);
  }

  void sleep({required int durationMinutes, required SleepQuality quality}) {
    _intRange('Sleep duration', durationMinutes, min: 1, max: 1440);
  }

  void steps({
    required int steps,
    required double distanceKm,
    required double caloriesBurned,
  }) {
    _intRange('Steps', steps, min: 0, max: 100000);
    _doubleRange('Distance', distanceKm, min: 0, max: 200);
    _doubleRange('Calories burned', caloriesBurned, min: 0, max: 10000);
  }

  void smoking({required int cigaretteCount, int? cravingLevel}) {
    _intRange('Cigarette count', cigaretteCount, min: 0, max: 200);
    if (cravingLevel != null) {
      _intRange('Craving level', cravingLevel, min: 1, max: 10);
    }
  }

  void measurement({
    double? weightKg,
    double? waistIn,
    double? chestIn,
    double? bicepsIn,
    double? neckIn,
    double? bodyFatPercent,
  }) {
    _nullableRange('Weight', weightKg, min: 1, max: 500);
    _nullableRange('Waist', waistIn, min: 1, max: 120);
    _nullableRange('Chest', chestIn, min: 1, max: 120);
    _nullableRange('Biceps', bicepsIn, min: 1, max: 60);
    _nullableRange('Neck', neckIn, min: 1, max: 60);
    _nullableRange('Body fat', bodyFatPercent, min: 0, max: 75);
    if (weightKg == null &&
        waistIn == null &&
        chestIn == null &&
        bicepsIn == null &&
        neckIn == null &&
        bodyFatPercent == null) {
      throw ArgumentError('At least one measurement value is required');
    }
  }

  void healthReading({
    required HealthMetricType metricType,
    required double value,
  }) {
    switch (metricType) {
      case HealthMetricType.heartRate:
      case HealthMetricType.restingHeartRate:
        _doubleRange('Heart rate', value, min: 20, max: 240);
      case HealthMetricType.spo2:
        _doubleRange('SpO2', value, min: 0, max: 100);
      case HealthMetricType.stress:
        _doubleRange('Stress', value, min: 0, max: 100);
      case HealthMetricType.hrv:
        _doubleRange('HRV', value, min: 0, max: 300);
      default:
        _doubleRange('Health reading', value, min: 0, max: 100000);
    }
  }

  void _intRange(
    String label,
    int value, {
    required int min,
    required int max,
  }) {
    if (value < min || value > max) {
      throw ArgumentError('$label must be between $min and $max');
    }
  }

  void _doubleRange(
    String label,
    double value, {
    required double min,
    required double max,
  }) {
    if (value < min || value > max) {
      throw ArgumentError('$label must be between $min and $max');
    }
  }

  void _nullableRange(
    String label,
    double? value, {
    required double min,
    required double max,
  }) {
    if (value == null) {
      return;
    }
    _doubleRange(label, value, min: min, max: max);
  }
}
