import 'package:sqflite/sqflite.dart';

import 'schema/database_schema.dart';
import 'schema/migration_v1.dart';
import 'schema/migration_v2.dart';
import 'schema/migration_v3.dart';
import 'schema/migration_v4.dart';
import 'schema/migration_v5.dart';
import 'schema/migration_v6.dart';
import 'schema/migration_v7.dart';
import 'schema/migration_v8.dart';
import 'schema/migration_v9.dart';
import 'schema/migration_v10.dart';

final class D365Database {
  D365Database({required this.path, DatabaseFactory? factory})
    : _factory = factory;

  factory D365Database.inMemory({DatabaseFactory? factory}) {
    return D365Database(path: inMemoryDatabasePath, factory: factory);
  }

  final String path;
  final DatabaseFactory? _factory;
  Database? _database;

  bool get isOpen => _database?.isOpen ?? false;

  Future<Database> open() async {
    _database ??= await (_factory ?? databaseFactory).openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: D365DatabaseSchema.version,
        onConfigure: D365DatabaseSchema.configure,
        onCreate: (db, version) async {
          await MigrationV1.create(db);
          if (version >= 2) {
            await MigrationV2.create(db);
          }
          if (version >= 3) {
            await MigrationV3.create(db);
          }
          if (version >= 4) {
            await MigrationV4.create(db);
          }
          if (version >= 5) {
            await MigrationV5.create(db);
          }
          if (version >= 6) {
            await MigrationV6.create(db);
          }
          if (version >= 7) {
            await MigrationV7.create(db);
          }
          if (version >= 8) {
            await MigrationV8.create(db);
          }
          if (version >= 9) {
            await MigrationV9.create(db);
          }
          if (version >= 10) {
            await MigrationV10.create(db);
          }
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 1 && newVersion >= 1) {
            await MigrationV1.create(db);
          }
          if (oldVersion < 2 && newVersion >= 2) {
            await MigrationV2.create(db);
          }
          if (oldVersion < 3 && newVersion >= 3) {
            await MigrationV3.create(db);
          }
          if (oldVersion < 4 && newVersion >= 4) {
            await MigrationV4.create(db);
          }
          if (oldVersion < 5 && newVersion >= 5) {
            await MigrationV5.create(db);
          }
          if (oldVersion < 6 && newVersion >= 6) {
            await MigrationV6.create(db);
          }
          if (oldVersion < 7 && newVersion >= 7) {
            await MigrationV7.create(db);
          }
          if (oldVersion < 8 && newVersion >= 8) {
            await MigrationV8.create(db);
          }
          if (oldVersion < 9 && newVersion >= 9) {
            await MigrationV9.create(db);
          }
          if (oldVersion < 10 && newVersion >= 10) {
            await MigrationV10.create(db);
          }
        },
      ),
    );
    return _database!;
  }

  Database requireOpenDatabase() {
    final database = _database;
    if (database == null || !database.isOpen) {
      throw StateError('D365 database is not open');
    }
    return database;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
