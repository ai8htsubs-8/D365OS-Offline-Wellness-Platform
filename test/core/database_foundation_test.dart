import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/models/audit_log_model.dart';
import 'package:d365_ritual_os/core/database/models/ritual_task_model.dart';
import 'package:d365_ritual_os/core/database/models/smoking_log_model.dart';
import 'package:d365_ritual_os/core/database/models/step_log_model.dart';
import 'package:d365_ritual_os/core/database/repositories/achievement_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/audit_log_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/daily_plan_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/smoking_log_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/step_log_repository.dart';
import 'package:d365_ritual_os/core/database/seed/database_seeder.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'database initializes with foreign keys enabled and current schema version',
    () async {
      final db = database.requireOpenDatabase();
      final foreignKeys = await db.rawQuery('PRAGMA foreign_keys');

      expect(await db.getVersion(), D365DatabaseSchema.version);
      expect(foreignKeys.single.values.single, 1);
    },
  );

  test('migrations create all required tables', () async {
    final db = database.requireOpenDatabase();
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    final tableNames = rows.map((row) => row['name'] as String).toSet();

    expect(tableNames, containsAll(D365DatabaseSchema.requiredTables));
    expect(tableNames.length, D365DatabaseSchema.requiredTables.length);
  });

  test('migrations create required indexes', () async {
    final db = database.requireOpenDatabase();
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%' ORDER BY name",
    );
    final indexNames = rows.map((row) => row['name'] as String).toSet();

    expect(indexNames, containsAll(D365DatabaseSchema.requiredIndexes));
  });

  test('default settings and achievements seed exactly once', () async {
    final db = database.requireOpenDatabase();
    final seeder = DatabaseSeeder(db);
    await seeder.seedDefaultSettings();
    await seeder.seedDefaultSettings();
    await seeder.seedDefaultAchievements();
    await seeder.seedDefaultAchievements();

    final settings = AppSettingsRepository(db);
    final achievements = AchievementRepository(db);

    expect(await settings.getValue('app_name'), 'D365OS');
    expect(await settings.getValue('steps_target'), '8000');
    expect(await settings.getValue('smoking_tracking_enabled'), 'true');
    expect(await settings.getValue('health_connect_enabled'), 'false');
    expect(await settings.getValue('notifications_enabled'), 'false');
    expect(await settings.getValue('notification_quiet_start_hour'), '22');
    expect(await settings.getValue('notification_quiet_end_hour'), '6');
    expect(await achievements.list(), hasLength(7));
  });

  test(
    '365-day plan seeding creates exactly 365 rows and is idempotent',
    () async {
      final db = database.requireOpenDatabase();
      final seeder = DatabaseSeeder(db);
      final startDate = DateTime.utc(2026, 1, 1);

      await seeder.seedDailyPlans(startDate: startDate);
      await seeder.seedDailyPlans(startDate: startDate);

      final plans = await DailyPlanRepository(db).list();

      expect(plans, hasLength(365));
      expect(plans.first.dayNumber, 1);
      expect(plans.first.phaseNumber, 1);
      expect(plans.first.title, 'Day 1 - Foundation Reset');
      expect(plans.last.dayNumber, 365);
      expect(plans.last.phaseNumber, 5);
      expect(plans.last.status, DailyPlanStatus.planned);
    },
  );

  test('phase mapping is correct for 365-day plans', () {
    expect(DatabaseSeeder.phaseForDay(1).phaseNumber, 1);
    expect(DatabaseSeeder.phaseForDay(30).phaseNumber, 1);
    expect(DatabaseSeeder.phaseForDay(31).phaseNumber, 2);
    expect(DatabaseSeeder.phaseForDay(90).phaseNumber, 2);
    expect(DatabaseSeeder.phaseForDay(91).phaseNumber, 3);
    expect(DatabaseSeeder.phaseForDay(180).phaseNumber, 3);
    expect(DatabaseSeeder.phaseForDay(181).phaseNumber, 4);
    expect(DatabaseSeeder.phaseForDay(270).phaseNumber, 4);
    expect(DatabaseSeeder.phaseForDay(271).phaseNumber, 5);
    expect(DatabaseSeeder.phaseForDay(365).phaseNumber, 5);
  });

  test(
    'ritual task repository create, read, update, and soft delete works',
    () async {
      final repository = RitualTaskRepository(database.requireOpenDatabase());
      final created = await repository.create(
        RitualTaskModel.create(
          taskDate: '2026-01-01',
          category: TaskCategory.movement,
          title: 'Morning walk',
          status: TaskStatus.pending,
          priority: TaskPriority.normal,
        ),
      );

      final loaded = await repository.getById(created.id!);
      final byDate = await repository.getByDate('2026-01-01');
      final updated = await repository.update(
        loaded!.copyWith(
          status: TaskStatus.completed,
          completedAt: '2026-01-01T07:30:00.000Z',
        ),
      );
      await repository.softDelete(updated.id!);

      expect(loaded.title, 'Morning walk');
      expect(byDate, hasLength(1));
      expect(updated.status, TaskStatus.completed);
      expect(await repository.getByDate('2026-01-01'), isEmpty);
      expect(
        (await repository.getById(
          updated.id!,
          includeDeleted: true,
        ))?.deletedAt,
        isNotNull,
      );
    },
  );

  test('step log repository creates and reads by date', () async {
    final repository = StepLogRepository(database.requireOpenDatabase());
    await repository.create(
      StepLogModel.create(
        logDate: '2026-01-01',
        steps: 8200,
        distanceKm: 6.1,
        caloriesBurned: 310,
        source: DataSource.manual,
      ),
    );

    final logs = await repository.getByDate('2026-01-01');

    expect(logs, hasLength(1));
    expect(logs.single.steps, 8200);
  });

  test('smoking log repository creates and reads by date', () async {
    final repository = SmokingLogRepository(database.requireOpenDatabase());
    await repository.create(
      SmokingLogModel.create(
        logDate: '2026-01-01',
        cigaretteCount: 3,
        cravingLevel: 4,
        triggerNotes: 'after lunch',
      ),
    );

    final logs = await repository.getByDate('2026-01-01');

    expect(logs, hasLength(1));
    expect(logs.single.cigaretteCount, 3);
  });

  test('audit log insert works', () async {
    final repository = AuditLogRepository(database.requireOpenDatabase());
    final created = await repository.create(
      AuditLogModel.create(
        eventType: 'database_seed',
        entityType: 'system',
        message: 'Default settings seeded',
      ),
    );

    final logs = await repository.list();

    expect(created.id, isNotNull);
    expect(logs.single.message, 'Default settings seeded');
  });
}
