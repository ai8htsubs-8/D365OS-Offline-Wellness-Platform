import 'package:sqflite/sqflite.dart';

final class MigrationV6 {
  const MigrationV6._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS appearance_routine_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      log_date TEXT NOT NULL,
      category TEXT NOT NULL,
      action TEXT NOT NULL,
      completed INTEGER NOT NULL DEFAULT 1,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      UNIQUE(log_date, category, action)
    )''',
    '''CREATE TABLE IF NOT EXISTS appearance_snapshots (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      snapshot_date TEXT NOT NULL UNIQUE,
      overall_appearance_score REAL NOT NULL,
      beard_score REAL NOT NULL,
      buzz_cut_score REAL NOT NULL,
      skin_score REAL NOT NULL,
      scalp_score REAL NOT NULL,
      photo_compliance_score REAL NOT NULL,
      routine_completion_score REAL NOT NULL,
      consistency_score REAL NOT NULL,
      buzz_cut_schedule_json TEXT NOT NULL,
      warnings_json TEXT NOT NULL,
      recommendations_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_appearance_routine_logs_date ON appearance_routine_logs(log_date)',
    'CREATE INDEX IF NOT EXISTS idx_appearance_routine_logs_category_action ON appearance_routine_logs(category, action)',
    'CREATE UNIQUE INDEX IF NOT EXISTS idx_appearance_routine_logs_date_category_action ON appearance_routine_logs(log_date, category, action)',
    'CREATE INDEX IF NOT EXISTS idx_appearance_snapshots_date ON appearance_snapshots(snapshot_date)',
    'CREATE INDEX IF NOT EXISTS idx_appearance_snapshots_score ON appearance_snapshots(overall_appearance_score)',
  ];
}
