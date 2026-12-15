import '../exceptions/result.dart';
import 'notification_service.dart';
import 'reminder_repository.dart';

final class ReminderScheduler {
  const ReminderScheduler({
    required this.repository,
    required this.notificationService,
  });

  final ReminderRepository repository;
  final NotificationService notificationService;

  Future<Result<int>> scheduleDueReminders({required DateTime now}) async {
    final dueResult = await repository.dueReminders(now);
    if (dueResult.isFailure) {
      return Result<int>.failure(dueResult.failureOrNull!);
    }

    var scheduledCount = 0;
    for (final reminder in dueResult.valueOrNull!) {
      final scheduleResult = await notificationService.schedule(reminder);
      if (scheduleResult.isFailure) {
        return Result<int>.failure(scheduleResult.failureOrNull!);
      }
      final markResult = await repository.markScheduled(reminder.id, now);
      if (markResult.isFailure) {
        return Result<int>.failure(markResult.failureOrNull!);
      }
      scheduledCount++;
    }
    return Result<int>.success(scheduledCount);
  }
}
