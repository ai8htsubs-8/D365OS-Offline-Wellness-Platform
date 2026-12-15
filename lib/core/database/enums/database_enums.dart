enum TaskStatus { pending, completed, skipped, postponed }

enum TaskCategory {
  fitness,
  movement,
  nutrition,
  water,
  sleep,
  grooming,
  scalp,
  smoking,
  measurement,
  photo,
  recovery,
  mindset,
  custom,
}

enum TaskPriority { low, normal, high, critical }

enum DailyPlanStatus { planned, active, completed, missed }

enum WorkoutStatus { planned, completed, skipped }

enum WorkoutIntensity { low, moderate, high }

enum HealthMetricType {
  heartRate,
  restingHeartRate,
  spo2,
  stress,
  calories,
  hrv,
  bloodPressureSystolic,
  bloodPressureDiastolic,
  custom,
}

enum DataSource { manual, phone, smartwatch, healthConnect, imported }

enum MealType { breakfast, lunch, dinner, snack, tea, custom }

enum PhotoType { front, left, right, top, fullBody, custom }

enum GroomingType {
  beardTrim,
  beardLineup,
  faceWash,
  moisturizer,
  sunscreen,
  perfume,
  nailTrim,
  custom,
}

enum ScalpCareType {
  buzzCut,
  scalpWash,
  scalpMoisturize,
  scalpMassage,
  sunscreen,
  custom,
}

enum ReminderType {
  water,
  workout,
  walk,
  sleep,
  grooming,
  scalp,
  smoking,
  measurement,
  photo,
  custom,
}

enum ReportType { daily, weekly, monthly, annual }

T enumFromName<T extends Enum>(Iterable<T> values, String value, T fallback) {
  return values.firstWhere(
    (item) => item.name == value,
    orElse: () => fallback,
  );
}
