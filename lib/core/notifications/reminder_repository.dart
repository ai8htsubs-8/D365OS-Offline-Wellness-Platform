import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../database/models/model_helpers.dart';
import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import 'reminder.dart';

abstract interface class ReminderRepository {
  Future<Result<List<Reminder>>> dueReminders(DateTime now);
  Future<Result<List<Reminder>>> activeReminders();
  Future<Result<void>> upsert(Reminder reminder);
  Future<Result<void>> disable(String reminderId);
  Future<Result<void>> markScheduled(String reminderId, DateTime scheduledAt);
}

final class InMemoryReminderRepository implements ReminderRepository {
  InMemoryReminderRepository(Iterable<Reminder> reminders)
    : _reminders = <String, Reminder>{
        for (final reminder in reminders) reminder.id: reminder,
      };

  final Map<String, Reminder> _reminders;
  final List<String> scheduledReminderIds = <String>[];

  @override
  Future<Result<List<Reminder>>> dueReminders(DateTime now) async {
    final due =
        _reminders.values.where((reminder) => reminder.isDue(now)).toList()
          ..sort(
            (left, right) => left.priority.rank.compareTo(right.priority.rank),
          );
    return Result<List<Reminder>>.success(List<Reminder>.unmodifiable(due));
  }

  @override
  Future<Result<List<Reminder>>> activeReminders() async {
    final active =
        _reminders.values.where((item) => item.policy.enabled).toList()..sort(
          (left, right) => left.scheduledAt.compareTo(right.scheduledAt),
        );
    return Result<List<Reminder>>.success(List<Reminder>.unmodifiable(active));
  }

  @override
  Future<Result<void>> upsert(Reminder reminder) async {
    _reminders[reminder.id] = reminder;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> disable(String reminderId) async {
    _reminders.remove(reminderId);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> markScheduled(
    String reminderId,
    DateTime scheduledAt,
  ) async {
    scheduledReminderIds.add(reminderId);
    return const Result<void>.success(null);
  }
}

final class SqliteNotificationReminderRepository implements ReminderRepository {
  const SqliteNotificationReminderRepository(this.db);

  static const String enginePrefix = 'm19:';

  final Database db;

  @override
  Future<Result<List<Reminder>>> dueReminders(DateTime now) async {
    try {
      final rows = await db.query(
        'reminders',
        where:
            'reminder_type LIKE ? AND enabled = 1 AND deleted_at IS NULL '
            'AND scheduled_time <= ?',
        whereArgs: <Object?>['$enginePrefix%', now.toUtc().toIso8601String()],
        orderBy: 'scheduled_time ASC, id ASC',
      );
      return Result<List<Reminder>>.success(
        rows.map(_fromMap).toList(growable: false),
      );
    } on Object catch (error) {
      return Result<List<Reminder>>.failure(
        DatabaseFailure(message: 'Unable to load due reminders', cause: error),
      );
    }
  }

  @override
  Future<Result<List<Reminder>>> activeReminders() async {
    try {
      final rows = await db.query(
        'reminders',
        where: 'reminder_type LIKE ? AND enabled = 1 AND deleted_at IS NULL',
        whereArgs: <Object?>['$enginePrefix%'],
        orderBy: 'scheduled_time ASC, id ASC',
      );
      return Result<List<Reminder>>.success(
        rows.map(_fromMap).toList(growable: false),
      );
    } on Object catch (error) {
      return Result<List<Reminder>>.failure(
        DatabaseFailure(
          message: 'Unable to load active reminders',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> upsert(Reminder reminder) async {
    try {
      await db.transaction((txn) async {
        final existing = await txn.query(
          'reminders',
          where: 'reminder_type = ?',
          whereArgs: <Object?>[reminder.id],
          orderBy: 'id ASC',
        );
        final now = utcNowIso();
        final values = _toMap(reminder, now: now);
        if (existing.isEmpty) {
          await txn.insert('reminders', values);
          return;
        }
        final retainedId = existing.first['id']! as int;
        values['created_at'] = existing.first['created_at'];
        await txn.update(
          'reminders',
          values,
          where: 'id = ?',
          whereArgs: <Object?>[retainedId],
        );
        final duplicateIds = existing
            .skip(1)
            .map((row) => row['id']! as int)
            .toList(growable: false);
        if (duplicateIds.isNotEmpty) {
          final placeholders = List<String>.filled(
            duplicateIds.length,
            '?',
          ).join(',');
          await txn.delete(
            'reminders',
            where: 'id IN ($placeholders)',
            whereArgs: duplicateIds.cast<Object?>(),
          );
        }
      });
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        DatabaseFailure(message: 'Unable to save reminder', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> disable(String reminderId) async {
    try {
      await db.update(
        'reminders',
        <String, Object?>{'enabled': 0, 'updated_at': utcNowIso()},
        where: 'reminder_type = ?',
        whereArgs: <Object?>[reminderId],
      );
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        DatabaseFailure(message: 'Unable to disable reminder', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> markScheduled(
    String reminderId,
    DateTime scheduledAt,
  ) async {
    try {
      await db.update(
        'reminders',
        <String, Object?>{
          'last_triggered_at': scheduledAt.toUtc().toIso8601String(),
          'updated_at': utcNowIso(),
        },
        where: 'reminder_type = ?',
        whereArgs: <Object?>[reminderId],
      );
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        DatabaseFailure(
          message: 'Unable to mark reminder scheduled',
          cause: error,
        ),
      );
    }
  }
}

Map<String, Object?> _toMap(Reminder reminder, {required String now}) {
  return <String, Object?>{
    'reminder_type': reminder.id,
    'title': reminder.title,
    'body': reminder.body,
    'scheduled_time': reminder.scheduledAt.toUtc().toIso8601String(),
    'repeat_policy': jsonEncode(<String, Object?>{
      'owner': 'notification_engine',
      'kind': reminder.kind?.name,
      'category': reminder.category.name,
      'priority': reminder.priority.name,
      'metadata': reminder.metadata,
    }),
    'enabled': reminder.policy.enabled ? 1 : 0,
    'last_triggered_at': null,
    'created_at': now,
    'updated_at': now,
    'deleted_at': null,
  };
}

Reminder _fromMap(Map<String, Object?> map) {
  final policy = _jsonMap(map['repeat_policy'] as String?);
  return Reminder(
    id: map['reminder_type']! as String,
    kind: _enumOrNull(NotificationKind.values, policy['kind'] as String?),
    category:
        _enumOrNull(ReminderCategory.values, policy['category'] as String?) ??
        ReminderCategory.system,
    priority:
        _enumOrNull(ReminderPriority.values, policy['priority'] as String?) ??
        ReminderPriority.medium,
    scheduledAt: DateTime.parse(map['scheduled_time']! as String).toLocal(),
    policy: (map['enabled'] as int? ?? 0) == 1
        ? ReminderPolicy.active()
        : ReminderPolicy.disabled(),
    title: map['title']! as String,
    body: map['body']! as String,
    metadata: _objectMap(policy['metadata']),
  );
}

Map<String, Object?> _jsonMap(String? value) {
  if (value == null || value.isEmpty) {
    return const <String, Object?>{};
  }
  try {
    return (jsonDecode(value) as Map<String, dynamic>).cast<String, Object?>();
  } on Object {
    return const <String, Object?>{};
  }
}

Map<String, Object?> _objectMap(Object? value) {
  return value is Map<String, dynamic>
      ? value.cast<String, Object?>()
      : const <String, Object?>{};
}

T? _enumOrNull<T extends Enum>(Iterable<T> values, String? name) {
  if (name == null) {
    return null;
  }
  for (final value in values) {
    if (value.name == name) {
      return value;
    }
  }
  return null;
}
