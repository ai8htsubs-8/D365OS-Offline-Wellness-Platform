import 'package:sqflite/sqflite.dart';

final class MigrationV4 {
  const MigrationV4._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    await _addColumnIfMissing(
      db,
      'workout_sessions',
      'plan_identifier',
      'TEXT',
    );
    await _addColumnIfMissing(db, 'workout_sessions', 'title', 'TEXT');
    await _addColumnIfMissing(db, 'workout_sessions', 'started_at', 'TEXT');
    await _addColumnIfMissing(db, 'workout_sessions', 'finished_at', 'TEXT');
    await _addColumnIfMissing(
      db,
      'workout_sessions',
      'estimated_duration_minutes',
      'INTEGER',
    );
    await _addColumnIfMissing(
      db,
      'workout_sessions',
      'actual_duration_minutes',
      'INTEGER',
    );
    await _addColumnIfMissing(
      db,
      'workout_sessions',
      'recovery_status',
      'TEXT',
    );
    await _addColumnIfMissing(db, 'workout_sessions', 'summary_json', 'TEXT');
    await _addColumnIfMissing(
      db,
      'workout_exercises',
      'exercise_identifier',
      'TEXT',
    );
    await _addColumnIfMissing(db, 'workout_exercises', 'group_title', 'TEXT');
    await _addColumnIfMissing(db, 'workout_exercises', 'body_part', 'TEXT');
    await _addColumnIfMissing(
      db,
      'workout_exercises',
      'set_index',
      'INTEGER DEFAULT 0',
    );
    await _addColumnIfMissing(
      db,
      'workout_exercises',
      'completed',
      'INTEGER DEFAULT 0',
    );
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    final exists = columns.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS workout_plans (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      identifier TEXT NOT NULL UNIQUE,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      goal TEXT NOT NULL,
      estimated_duration_minutes INTEGER NOT NULL,
      difficulty_level INTEGER NOT NULL,
      recovery_status TEXT NOT NULL,
      groups_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_workout_plans_identifier ON workout_plans(identifier)',
    'CREATE INDEX IF NOT EXISTS idx_workout_exercises_session ON workout_exercises(workout_session_id)',
  ];
}
