import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/models/ritual_task_model.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/notifications/notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  group('notification schedule engine', () {
    test('creates all approved reminder kinds within seven days', () {
      final now = DateTime(2026, 7, 18, 5);
      final context = _context(
        start: DateTime(2026, 7, 18),
        tasks: <RitualTaskModel>[
          _task(TaskCategory.fitness),
          _task(TaskCategory.grooming),
        ],
      );

      final reminders = const NotificationScheduleEngine().generate(
        now: now,
        preferences: const NotificationPreferences(enabled: true),
        context: context,
      );

      expect(reminders.map((item) => item.kind).toSet(), {
        ...NotificationKind.values,
      });
      expect(reminders.every((item) => item.id.startsWith('m19:')), isTrue);
      expect(
        reminders.every(
          (item) =>
              item.scheduledAt.isAfter(now) &&
              !item.scheduledAt.isAfter(DateTime(2026, 7, 24, 23, 59)),
        ),
        isTrue,
      );
      expect(
        reminders.every((item) => item.title == 'D365OS reminder'),
        isTrue,
      );
      expect(
        reminders.every(
          (item) => !const QuietHours().contains(item.scheduledAt),
        ),
        isTrue,
      );
    });

    test('moves reminders out of configured quiet hours', () {
      final reminders = const NotificationScheduleEngine().generate(
        now: DateTime(2026, 7, 18, 5),
        preferences: const NotificationPreferences(
          enabled: true,
          quietHours: QuietHours(startHour: 18, endHour: 8),
        ),
        context: _context(start: DateTime(2026, 7, 18)),
      );

      final sleep = reminders.firstWhere(
        (item) => item.kind == NotificationKind.sleep,
      );
      expect(sleep.scheduledAt.hour, 8);
      expect(sleep.scheduledAt.day, 19);
      expect(
        reminders.every(
          (item) => !const QuietHours(
            startHour: 18,
            endHour: 8,
          ).contains(item.scheduledAt),
        ),
        isTrue,
      );
    });
  });

  test(
    'permission denial leaves notifications disabled and unscheduled',
    () async {
      final preferences = InMemoryNotificationPreferencesStore();
      final notifications = RecordingNotificationService();
      final service = NotificationEngineService(
        dataSource: _MemoryDataSource(_context(start: DateTime(2026, 7, 18))),
        repository: InMemoryReminderRepository(const <Reminder>[]),
        notificationService: notifications,
        permissionManager: const NotificationPermissionManager(
          client: FixedNotificationPermissionClient(false),
        ),
        preferencesStore: preferences,
        clock: () => DateTime(2026, 7, 18, 5),
      );

      final result = await service.setEnabled(true);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.permissionGranted, isFalse);
      expect((await preferences.load()).enabled, isFalse);
      expect(notifications.scheduledReminderIds, isEmpty);
    },
  );

  test('reconciliation cancels stale IDs and remains deduplicated', () async {
    final stale = Reminder(
      id: 'm19:hydration:2026-07-17:09',
      kind: NotificationKind.hydration,
      category: ReminderCategory.water,
      priority: ReminderPriority.medium,
      scheduledAt: DateTime(2026, 7, 17, 9),
      policy: ReminderPolicy.active(),
    );
    final repository = InMemoryReminderRepository(<Reminder>[stale]);
    final notifications = RecordingNotificationService();
    final service = NotificationEngineService(
      dataSource: _MemoryDataSource(_context(start: DateTime(2026, 7, 18))),
      repository: repository,
      notificationService: notifications,
      permissionManager: const NotificationPermissionManager(
        client: FixedNotificationPermissionClient(true),
      ),
      preferencesStore: InMemoryNotificationPreferencesStore(
        const NotificationPreferences(enabled: true),
      ),
      clock: () => DateTime(2026, 7, 18, 5),
    );

    final first = await service.reconcile();
    final firstCount = (await repository.activeReminders()).valueOrNull!.length;
    final second = await service.reconcile();
    final secondCount =
        (await repository.activeReminders()).valueOrNull!.length;

    expect(first.isSuccess, isTrue);
    expect(second.isSuccess, isTrue);
    expect(notifications.cancelledReminderIds, contains(stale.id));
    expect(firstCount, greaterThan(0));
    expect(secondCount, firstCount);
    expect(notifications.scheduledReminderIds.length, firstCount);
  });

  group('SQLite reminder persistence', () {
    late D365Database database;

    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() async {
      database = D365Database.inMemory(factory: databaseFactoryFfi);
      await database.open();
    });

    tearDown(() => database.close());

    test('upserts stable engine IDs and removes duplicate rows', () async {
      final db = database.requireOpenDatabase();
      final repository = SqliteNotificationReminderRepository(db);
      final reminder = Reminder(
        id: 'm19:hydration:2026-07-18:09',
        kind: NotificationKind.hydration,
        category: ReminderCategory.water,
        priority: ReminderPriority.medium,
        scheduledAt: DateTime(2026, 7, 18, 9),
        policy: ReminderPolicy.active(),
      );
      final raw = <String, Object?>{
        'reminder_type': reminder.id,
        'title': reminder.title,
        'body': reminder.body,
        'scheduled_time': reminder.scheduledAt.toUtc().toIso8601String(),
        'repeat_policy': '{}',
        'enabled': 1,
        'created_at': DateTime.utc(2026, 7, 18).toIso8601String(),
        'updated_at': DateTime.utc(2026, 7, 18).toIso8601String(),
      };
      await db.insert('reminders', raw);
      await db.insert('reminders', raw);

      final result = await repository.upsert(reminder);
      final rows = await db.query(
        'reminders',
        where: 'reminder_type = ?',
        whereArgs: <Object?>[reminder.id],
      );

      expect(result.isSuccess, isTrue);
      expect(rows, hasLength(1));
      expect((await repository.activeReminders()).valueOrNull, hasLength(1));
    });

    test('persists an intentionally empty reminder category set', () async {
      final store = DatabaseNotificationPreferencesStore(
        AppSettingsRepository(database.requireOpenDatabase()),
      );

      await store.save(
        const NotificationPreferences(
          enabled: true,
          enabledKinds: <NotificationKind>{},
        ),
      );
      final restored = await store.load();

      expect(restored.enabled, isTrue);
      expect(restored.enabledKinds, isEmpty);
      expect(restored.quietHours.startHour, 22);
      expect(restored.quietHours.endHour, 6);
    });
  });
}

NotificationScheduleContext _context({
  required DateTime start,
  List<RitualTaskModel> tasks = const <RitualTaskModel>[],
}) {
  return NotificationScheduleContext(
    startDate: start,
    endDate: start.add(const Duration(days: 6)),
    tasks: tasks,
    waterTargetMl: 3000,
    smokingTrackingEnabled: true,
    progressPhotoIntervalDays: 30,
    measurementIntervalDays: 7,
  );
}

RitualTaskModel _task(TaskCategory category) {
  return RitualTaskModel.create(
    taskDate: '2026-07-18',
    category: category,
    title: category.name,
  );
}

final class _MemoryDataSource implements NotificationDataSource {
  const _MemoryDataSource(this.context);

  final NotificationScheduleContext context;

  @override
  Future<NotificationScheduleContext> load({
    required DateTime now,
    required int horizonDays,
  }) async {
    expect(horizonDays, 7);
    return context;
  }
}
