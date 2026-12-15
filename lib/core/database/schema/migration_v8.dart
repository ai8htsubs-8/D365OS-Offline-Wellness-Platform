import 'package:sqflite/sqflite.dart';

final class MigrationV8 {
  const MigrationV8._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS insight_snapshots (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      snapshot_date TEXT NOT NULL UNIQUE,
      top_category TEXT NOT NULL,
      top_severity TEXT NOT NULL,
      trend TEXT NOT NULL,
      summary_message TEXT NOT NULL,
      insights_json TEXT NOT NULL,
      patterns_json TEXT NOT NULL,
      summary_json TEXT NOT NULL,
      warnings_json TEXT NOT NULL,
      recommendations_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_insight_snapshots_date ON insight_snapshots(snapshot_date)',
    'CREATE INDEX IF NOT EXISTS idx_insight_snapshots_category ON insight_snapshots(top_category)',
    'CREATE INDEX IF NOT EXISTS idx_insight_snapshots_severity ON insight_snapshots(top_severity)',
  ];
}
