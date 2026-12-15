import 'package:sqflite/sqflite.dart';

final class MigrationV2 {
  const MigrationV2._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS mission_instances (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      mission_date TEXT NOT NULL UNIQUE,
      template_identifier TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      focus_area TEXT NOT NULL,
      priority TEXT NOT NULL,
      recommended_habits_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE IF NOT EXISTS routine_instances (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      routine_date TEXT NOT NULL,
      routine_identifier TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      habit_identifiers_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      UNIQUE(routine_date, routine_identifier)
    )''',
    '''CREATE TABLE IF NOT EXISTS execution_plans (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      plan_date TEXT NOT NULL UNIQUE,
      mission_instance_id INTEGER NOT NULL,
      phase_number INTEGER NOT NULL,
      journey_day_number INTEGER NOT NULL,
      task_ids_json TEXT NOT NULL,
      scoring_categories_json TEXT NOT NULL,
      recommendation_ids_json TEXT NOT NULL,
      priority_order_json TEXT NOT NULL,
      warnings_json TEXT NOT NULL,
      recovery_suggestions_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      FOREIGN KEY (mission_instance_id) REFERENCES mission_instances(id) ON DELETE CASCADE
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_mission_instances_date ON mission_instances(mission_date)',
    'CREATE INDEX IF NOT EXISTS idx_routine_instances_date ON routine_instances(routine_date)',
    'CREATE INDEX IF NOT EXISTS idx_execution_plans_date ON execution_plans(plan_date)',
  ];
}
