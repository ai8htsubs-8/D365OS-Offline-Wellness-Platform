import 'package:sqflite/sqflite.dart';

final class MigrationV7 {
  const MigrationV7._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    await _addRecoveryScoreToDiscipline(db);
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
  }

  static Future<void> _addRecoveryScoreToDiscipline(Database db) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info(discipline_snapshots)',
    );
    final hasRecoveryScore = columns.any(
      (column) => column['name'] == 'recovery_score',
    );
    if (!hasRecoveryScore) {
      await db.execute(
        'ALTER TABLE discipline_snapshots ADD COLUMN recovery_score REAL NOT NULL DEFAULT 0',
      );
    }
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS recovery_snapshots (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      snapshot_date TEXT NOT NULL UNIQUE,
      recovery_score REAL NOT NULL,
      readiness_score REAL NOT NULL,
      risk_score REAL NOT NULL,
      consistency_score REAL NOT NULL,
      momentum_score REAL NOT NULL,
      trend TEXT NOT NULL,
      status TEXT NOT NULL,
      category TEXT NOT NULL,
      next_recovery_action TEXT NOT NULL,
      score_json TEXT NOT NULL,
      readiness_json TEXT NOT NULL,
      factors_json TEXT NOT NULL,
      warnings_json TEXT NOT NULL,
      recommendations_json TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_recovery_snapshots_date ON recovery_snapshots(snapshot_date)',
    'CREATE INDEX IF NOT EXISTS idx_recovery_snapshots_score ON recovery_snapshots(recovery_score)',
    'CREATE INDEX IF NOT EXISTS idx_recovery_snapshots_status ON recovery_snapshots(status)',
  ];
}
