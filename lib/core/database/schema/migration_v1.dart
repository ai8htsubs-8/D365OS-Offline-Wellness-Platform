import 'package:sqflite/sqflite.dart';

final class MigrationV1 {
  const MigrationV1._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS app_settings (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL,
      value_type TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS security_profile (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      pin_hash TEXT,
      pin_salt TEXT,
      pin_set_at TEXT,
      biometrics_enabled INTEGER NOT NULL DEFAULT 0,
      auto_lock_seconds INTEGER NOT NULL DEFAULT 300,
      failed_attempts INTEGER NOT NULL DEFAULT 0,
      locked_until TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS daily_plans (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      plan_date TEXT NOT NULL UNIQUE,
      phase_number INTEGER NOT NULL,
      day_number INTEGER NOT NULL UNIQUE,
      title TEXT NOT NULL,
      focus_area TEXT NOT NULL,
      status TEXT NOT NULL,
      discipline_score REAL,
      movement_score REAL,
      fitness_score REAL,
      recovery_score REAL,
      grooming_score REAL,
      nutrition_score REAL,
      overall_score REAL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS ritual_tasks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      daily_plan_id INTEGER,
      task_date TEXT NOT NULL,
      category TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT,
      target_value REAL,
      target_unit TEXT,
      actual_value REAL,
      actual_unit TEXT,
      status TEXT NOT NULL,
      priority TEXT NOT NULL,
      scheduled_time TEXT,
      completed_at TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      deleted_at TEXT,
      FOREIGN KEY (daily_plan_id) REFERENCES daily_plans(id) ON DELETE SET NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS workout_sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      session_date TEXT NOT NULL,
      workout_type TEXT NOT NULL,
      duration_minutes INTEGER NOT NULL,
      intensity TEXT NOT NULL,
      calories_burned REAL,
      status TEXT NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      deleted_at TEXT
    )''',
    '''CREATE TABLE IF NOT EXISTS workout_exercises (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      workout_session_id INTEGER NOT NULL,
      exercise_name TEXT NOT NULL,
      sets INTEGER NOT NULL,
      reps INTEGER NOT NULL,
      weight_kg REAL,
      duration_seconds INTEGER,
      distance_km REAL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (workout_session_id) REFERENCES workout_sessions(id) ON DELETE CASCADE
    )''',
    '''CREATE TABLE IF NOT EXISTS step_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      log_date TEXT NOT NULL,
      steps INTEGER NOT NULL,
      distance_km REAL NOT NULL,
      calories_burned REAL NOT NULL,
      source TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS health_readings (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      reading_date TEXT NOT NULL,
      reading_time TEXT,
      metric_type TEXT NOT NULL,
      metric_value REAL NOT NULL,
      metric_unit TEXT NOT NULL,
      source TEXT NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS water_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      log_date TEXT NOT NULL,
      amount_ml INTEGER NOT NULL,
      logged_at TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS sleep_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      sleep_date TEXT NOT NULL,
      sleep_start TEXT,
      sleep_end TEXT,
      duration_minutes INTEGER NOT NULL,
      sleep_quality INTEGER NOT NULL,
      source TEXT NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS nutrition_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      log_date TEXT NOT NULL,
      meal_type TEXT NOT NULL,
      food_name TEXT NOT NULL,
      quantity REAL NOT NULL,
      quantity_unit TEXT NOT NULL,
      calories REAL,
      protein_g REAL,
      carbs_g REAL,
      fat_g REAL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      deleted_at TEXT
    )''',
    '''CREATE TABLE IF NOT EXISTS body_measurements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      measurement_date TEXT NOT NULL,
      weight_kg REAL,
      waist_in REAL,
      chest_in REAL,
      biceps_in REAL,
      neck_in REAL,
      body_fat_percent REAL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS progress_photos (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      photo_date TEXT NOT NULL,
      photo_type TEXT NOT NULL,
      file_path TEXT NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      deleted_at TEXT
    )''',
    '''CREATE TABLE IF NOT EXISTS grooming_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      log_date TEXT NOT NULL,
      grooming_type TEXT NOT NULL,
      completed INTEGER NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS scalp_care_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      log_date TEXT NOT NULL,
      care_type TEXT NOT NULL,
      completed INTEGER NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS smoking_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      log_date TEXT NOT NULL,
      cigarette_count INTEGER NOT NULL,
      craving_level INTEGER,
      trigger_notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS reminders (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      reminder_type TEXT NOT NULL,
      title TEXT NOT NULL,
      body TEXT NOT NULL,
      scheduled_time TEXT NOT NULL,
      repeat_policy TEXT NOT NULL,
      enabled INTEGER NOT NULL,
      last_triggered_at TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      deleted_at TEXT
    )''',
    '''CREATE TABLE IF NOT EXISTS achievements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      achievement_key TEXT NOT NULL UNIQUE,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      unlocked_at TEXT,
      progress_value REAL NOT NULL DEFAULT 0,
      target_value REAL NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS reports (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      report_type TEXT NOT NULL,
      period_start TEXT NOT NULL,
      period_end TEXT NOT NULL,
      summary_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS backup_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      backup_type TEXT NOT NULL,
      file_path TEXT NOT NULL,
      checksum TEXT NOT NULL,
      created_at TEXT NOT NULL,
      notes TEXT
    )''',
    '''CREATE TABLE IF NOT EXISTS audit_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      event_type TEXT NOT NULL,
      entity_type TEXT NOT NULL,
      entity_id INTEGER,
      message TEXT NOT NULL,
      metadata_json TEXT,
      created_at TEXT NOT NULL
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_daily_plans_plan_date ON daily_plans(plan_date)',
    'CREATE INDEX IF NOT EXISTS idx_ritual_tasks_task_date ON ritual_tasks(task_date)',
    'CREATE INDEX IF NOT EXISTS idx_ritual_tasks_daily_plan_id ON ritual_tasks(daily_plan_id)',
    'CREATE INDEX IF NOT EXISTS idx_workout_sessions_session_date ON workout_sessions(session_date)',
    'CREATE INDEX IF NOT EXISTS idx_step_logs_log_date ON step_logs(log_date)',
    'CREATE INDEX IF NOT EXISTS idx_health_readings_date_metric ON health_readings(reading_date, metric_type)',
    'CREATE INDEX IF NOT EXISTS idx_water_logs_log_date ON water_logs(log_date)',
    'CREATE INDEX IF NOT EXISTS idx_sleep_logs_sleep_date ON sleep_logs(sleep_date)',
    'CREATE INDEX IF NOT EXISTS idx_nutrition_logs_log_date ON nutrition_logs(log_date)',
    'CREATE INDEX IF NOT EXISTS idx_body_measurements_measurement_date ON body_measurements(measurement_date)',
    'CREATE INDEX IF NOT EXISTS idx_progress_photos_photo_date ON progress_photos(photo_date)',
    'CREATE INDEX IF NOT EXISTS idx_grooming_logs_log_date ON grooming_logs(log_date)',
    'CREATE INDEX IF NOT EXISTS idx_scalp_care_logs_log_date ON scalp_care_logs(log_date)',
    'CREATE INDEX IF NOT EXISTS idx_smoking_logs_log_date ON smoking_logs(log_date)',
    'CREATE INDEX IF NOT EXISTS idx_reminders_scheduled_time ON reminders(scheduled_time)',
    'CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at ON audit_logs(created_at)',
  ];
}
