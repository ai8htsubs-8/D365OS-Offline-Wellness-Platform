import 'package:sqflite/sqflite.dart';

final class MigrationV3 {
  const MigrationV3._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS discipline_snapshots (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      snapshot_date TEXT NOT NULL UNIQUE,
      overall_score REAL NOT NULL,
      movement_score REAL NOT NULL,
      hydration_score REAL NOT NULL,
      sleep_score REAL NOT NULL,
      nutrition_score REAL NOT NULL,
      appearance_score REAL NOT NULL,
      smoking_score REAL NOT NULL,
      routine_score REAL NOT NULL,
      mission_score REAL NOT NULL,
      completion_score REAL NOT NULL,
      consistency_score REAL NOT NULL,
      warnings_json TEXT NOT NULL,
      recommendations_json TEXT NOT NULL,
      next_priority TEXT NOT NULL,
      today_success INTEGER NOT NULL,
      seven_day_success_rate REAL NOT NULL,
      thirty_day_success_rate REAL NOT NULL,
      current_streak INTEGER NOT NULL,
      longest_streak INTEGER NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_discipline_snapshots_date ON discipline_snapshots(snapshot_date)',
  ];
}
