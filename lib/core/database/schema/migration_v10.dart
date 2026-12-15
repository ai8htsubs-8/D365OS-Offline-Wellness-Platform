import 'package:sqflite/sqflite.dart';

final class MigrationV10 {
  const MigrationV10._();
  static Future<void> create(Database db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS user_profile (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      preferred_name TEXT NOT NULL, preferred_address TEXT, birth_year INTEGER, age_range TEXT, gender TEXT,
      locale TEXT NOT NULL, timezone TEXT NOT NULL, unit_system TEXT NOT NULL, primary_goal TEXT NOT NULL,
      secondary_goals_json TEXT NOT NULL, custom_primary_goal TEXT, height_value REAL, height_unit TEXT, weight_value REAL, weight_unit TEXT, waist_value REAL, body_fat_percentage REAL, measurement_unit TEXT, fitness_experience TEXT NOT NULL, mobility_level TEXT NOT NULL, activity_level TEXT NOT NULL, exercise_environment TEXT NOT NULL, equipment_json TEXT NOT NULL, wake_time TEXT, sleep_time TEXT, work_start TEXT, work_end TEXT, lunch_time TEXT, preferred_workout_time TEXT, workout_days_json TEXT NOT NULL, weekend_behavior TEXT NOT NULL, quiet_start TEXT NOT NULL, quiet_end TEXT NOT NULL, nutrition_preference TEXT NOT NULL, nutrition_exclusions_json TEXT NOT NULL, allergies_json TEXT NOT NULL, intolerances_json TEXT NOT NULL, disliked_foods_json TEXT NOT NULL, religious_exclusions_json TEXT NOT NULL, custom_exclusions_json TEXT NOT NULL, smoking_enabled INTEGER NOT NULL DEFAULT 0, smoking_baseline INTEGER, smoking_goal INTEGER, enabled_modules_json TEXT NOT NULL, notification_preferences_json TEXT NOT NULL, health_preferences_json TEXT NOT NULL, appearance_preferences_json TEXT NOT NULL, profile_complete INTEGER NOT NULL DEFAULT 0, journey_start_date TEXT, temperature_unit TEXT NOT NULL, distance_unit TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL
    )''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_profile_updated_at ON user_profile(updated_at)',
    );
  }
}
