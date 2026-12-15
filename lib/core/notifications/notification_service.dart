import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import 'reminder.dart';

abstract interface class NotificationService {
  Future<Result<void>> initialize();
  Future<Result<void>> schedule(Reminder reminder);
  Future<Result<void>> cancel(String reminderId);
}

final class FlutterLocalNotificationService implements NotificationService {
  FlutterLocalNotificationService(this.plugin);

  static const String channelId = 'd365os_reminders';
  static const String channelName = 'D365OS reminders';
  static const String channelDescription =
      'Private local routine and progress reminders';

  final FlutterLocalNotificationsPlugin plugin;
  bool _initialized = false;

  @override
  Future<Result<void>> initialize() async {
    if (_initialized) {
      return const Result<void>.success(null);
    }
    try {
      timezone_data.initializeTimeZones();
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await plugin.initialize(settings);
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              channelId,
              channelName,
              description: channelDescription,
              importance: Importance.defaultImportance,
            ),
          );
      _initialized = true;
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        UnknownFailure(
          message: 'Unable to initialize local notifications',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> schedule(Reminder reminder) async {
    final initialized = await initialize();
    if (initialized.isFailure) {
      return initialized;
    }
    try {
      final visibility = reminder.metadata['private'] == true
          ? NotificationVisibility.private
          : NotificationVisibility.public;
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          visibility: visibility,
          category: AndroidNotificationCategory.reminder,
        ),
      );
      await plugin.zonedSchedule(
        reminder.platformId,
        reminder.title,
        reminder.body,
        timezone.TZDateTime.from(reminder.scheduledAt.toUtc(), timezone.UTC),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: reminder.kind?.name,
      );
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        UnknownFailure(
          message: 'Unable to schedule local notification',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> cancel(String reminderId) async {
    try {
      await plugin.cancel(_platformId(reminderId));
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        UnknownFailure(
          message: 'Unable to cancel local notification',
          cause: error,
        ),
      );
    }
  }
}

final class RecordingNotificationService implements NotificationService {
  final List<String> scheduledReminderIds = <String>[];
  final List<String> cancelledReminderIds = <String>[];
  bool initialized = false;

  @override
  Future<Result<void>> initialize() async {
    initialized = true;
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> schedule(Reminder reminder) async {
    scheduledReminderIds.remove(reminder.id);
    scheduledReminderIds.add(reminder.id);
    return const Result<void>.success(null);
  }

  @override
  Future<Result<void>> cancel(String reminderId) async {
    cancelledReminderIds.add(reminderId);
    scheduledReminderIds.remove(reminderId);
    return const Result<void>.success(null);
  }
}

int _platformId(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}
