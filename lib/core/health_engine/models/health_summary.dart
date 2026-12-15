import '../../database/enums/database_enums.dart';

enum SleepQuality { poor, average, good, excellent }

enum SmokingReductionSignal { noPreviousData, lower, same, higher }

final class HealthSummary {
  const HealthSummary({
    required this.localDate,
    required this.steps,
    required this.stepsTarget,
    required this.stepsCompletionPercent,
    required this.distanceKm,
    required this.caloriesBurned,
    required this.waterMl,
    required this.waterTargetMl,
    required this.waterCompletionPercent,
    required this.sleepMinutes,
    required this.sleepTargetMinutes,
    required this.sleepCompletionPercent,
    required this.sleepQuality,
    required this.cigaretteCount,
    required this.smokingTracked,
    required this.smokingReductionSignal,
    required this.weightKg,
    required this.waistIn,
    required this.chestIn,
    required this.bicepsIn,
    required this.neckIn,
    required this.bodyFatPercent,
    required this.latestHeartRate,
    required this.latestRestingHeartRate,
    required this.latestSpo2,
    required this.latestStress,
    required this.latestHrv,
    this.nutritionCalories = 0,
    this.nutritionProteinG = 0,
    this.nutritionCarbsG = 0,
    this.nutritionFatG = 0,
    this.nutritionCompletionPercent = 0,
    this.movementFromHealthConnect = false,
    this.sleepFromHealthConnect = false,
    this.vitalsFromHealthConnect = false,
    this.healthConnectWorkoutCount = 0,
    required this.overallHealthCompletionPercent,
    required this.warnings,
    required this.recommendations,
  });

  final String localDate;
  final int steps;
  final int stepsTarget;
  final double stepsCompletionPercent;
  final double distanceKm;
  final double caloriesBurned;
  final int waterMl;
  final int waterTargetMl;
  final double waterCompletionPercent;
  final int sleepMinutes;
  final int sleepTargetMinutes;
  final double sleepCompletionPercent;
  final SleepQuality? sleepQuality;
  final int cigaretteCount;
  final bool smokingTracked;
  final SmokingReductionSignal smokingReductionSignal;
  final double? weightKg;
  final double? waistIn;
  final double? chestIn;
  final double? bicepsIn;
  final double? neckIn;
  final double? bodyFatPercent;
  final double? latestHeartRate;
  final double? latestRestingHeartRate;
  final double? latestSpo2;
  final double? latestStress;
  final double? latestHrv;
  final double nutritionCalories;
  final double nutritionProteinG;
  final double nutritionCarbsG;
  final double nutritionFatG;
  final double nutritionCompletionPercent;
  final bool movementFromHealthConnect;
  final bool sleepFromHealthConnect;
  final bool vitalsFromHealthConnect;
  final int healthConnectWorkoutCount;
  final double overallHealthCompletionPercent;
  final List<String> warnings;
  final List<String> recommendations;

  double? latestVital(HealthMetricType type) {
    return switch (type) {
      HealthMetricType.heartRate => latestHeartRate,
      HealthMetricType.restingHeartRate => latestRestingHeartRate,
      HealthMetricType.spo2 => latestSpo2,
      HealthMetricType.stress => latestStress,
      HealthMetricType.hrv => latestHrv,
      _ => null,
    };
  }
}
