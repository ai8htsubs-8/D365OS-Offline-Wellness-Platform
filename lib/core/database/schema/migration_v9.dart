import 'package:sqflite/sqflite.dart';

final class MigrationV9 {
  const MigrationV9._();

  static Future<void> create(Database db) async {
    for (final statement in _tableStatements) {
      await db.execute(statement);
    }
    for (final statement in _indexStatements) {
      await db.execute(statement);
    }
    await db.insert('app_settings', <String, Object?>{
      'key': 'health_connect_enabled',
      'value': 'false',
      'value_type': 'bool',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  static const List<String> _tableStatements = <String>[
    '''CREATE TABLE IF NOT EXISTS health_connect_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      provider_id TEXT NOT NULL,
      external_id TEXT NOT NULL,
      metric_type TEXT NOT NULL,
      numeric_value REAL,
      unit TEXT NOT NULL,
      start_time TEXT NOT NULL,
      end_time TEXT NOT NULL,
      local_date TEXT NOT NULL,
      source_id TEXT NOT NULL,
      source_name TEXT NOT NULL,
      recording_method TEXT NOT NULL,
      payload_json TEXT,
      imported_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      UNIQUE(provider_id, external_id, metric_type)
    )''',
    '''CREATE TABLE IF NOT EXISTS health_connect_sync_runs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      started_at TEXT NOT NULL,
      completed_at TEXT NOT NULL,
      status TEXT NOT NULL,
      fetched_count INTEGER NOT NULL,
      inserted_count INTEGER NOT NULL,
      updated_count INTEGER NOT NULL,
      source_count INTEGER NOT NULL,
      message TEXT,
      error_message TEXT
    )''',
  ];

  static const List<String> _indexStatements = <String>[
    'CREATE INDEX IF NOT EXISTS idx_health_connect_records_date_metric ON health_connect_records(local_date, metric_type)',
    'CREATE INDEX IF NOT EXISTS idx_health_connect_records_source ON health_connect_records(source_id, local_date)',
    'CREATE INDEX IF NOT EXISTS idx_health_connect_sync_completed ON health_connect_sync_runs(completed_at)',
  ];
}
