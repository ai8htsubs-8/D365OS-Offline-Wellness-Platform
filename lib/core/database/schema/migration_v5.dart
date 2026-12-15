import 'package:sqflite/sqflite.dart';

final class MigrationV5 {
  const MigrationV5._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS transformation_snapshots (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      snapshot_date TEXT NOT NULL UNIQUE,
      overall_transformation_score REAL NOT NULL,
      discipline_score REAL NOT NULL,
      health_score REAL NOT NULL,
      exercise_score REAL NOT NULL,
      nutrition_score REAL NOT NULL,
      recovery_score REAL NOT NULL,
      appearance_score REAL NOT NULL,
      adherence_score REAL NOT NULL,
      momentum_score REAL NOT NULL,
      readiness_score REAL NOT NULL,
      risk_level TEXT NOT NULL,
      risk_json TEXT NOT NULL,
      next_best_action_json TEXT NOT NULL,
      warnings_json TEXT NOT NULL,
      recommendations_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_transformation_snapshots_date ON transformation_snapshots(snapshot_date)',
    'CREATE INDEX IF NOT EXISTS idx_transformation_snapshots_overall_score ON transformation_snapshots(overall_transformation_score)',
    'CREATE INDEX IF NOT EXISTS idx_transformation_snapshots_risk_level ON transformation_snapshots(risk_level)',
  ];
}
