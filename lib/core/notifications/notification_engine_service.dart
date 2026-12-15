import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import 'notification_data_source.dart';
import 'notification_permission_manager.dart';
import 'notification_preferences_repository.dart';
import 'notification_schedule_engine.dart';
import 'notification_service.dart';
import 'reminder.dart';
import 'reminder_repository.dart';

typedef NotificationClock = DateTime Function();

final class NotificationSyncResult {
  const NotificationSyncResult({
    required this.enabled,
    required this.permissionGranted,
    required this.scheduledCount,
    required this.cancelledCount,
  });

  final bool enabled;
  final bool permissionGranted;
  final int scheduledCount;
  final int cancelledCount;
}

final class NotificationEngineStatus {
  const NotificationEngineStatus({
    required this.preferences,
    required this.permissionGranted,
    required this.activeReminderCount,
  });

  final NotificationPreferences preferences;
  final bool permissionGranted;
  final int activeReminderCount;
}

final class NotificationEngineService {
  const NotificationEngineService({
    required this.dataSource,
    required this.repository,
    required this.notificationService,
    required this.permissionManager,
    required this.preferencesStore,
    this.scheduleEngine = const NotificationScheduleEngine(),
    this.clock = _now,
    this.horizonDays = 7,
  }) : assert(horizonDays > 0 && horizonDays <= 7);

  final NotificationDataSource dataSource;
  final ReminderRepository repository;
  final NotificationService notificationService;
  final NotificationPermissionManager permissionManager;
  final NotificationPreferencesStore preferencesStore;
  final NotificationScheduleEngine scheduleEngine;
  final NotificationClock clock;
  final int horizonDays;

  Future<Result<NotificationEngineStatus>> status() async {
    try {
      final preferences = await preferencesStore.load();
      final permission = await permissionManager.areNotificationsEnabled();
      if (permission.isFailure) {
        return Result<NotificationEngineStatus>.failure(
          permission.failureOrNull!,
        );
      }
      final active = await repository.activeReminders();
      if (active.isFailure) {
        return Result<NotificationEngineStatus>.failure(active.failureOrNull!);
      }
      return Result<NotificationEngineStatus>.success(
        NotificationEngineStatus(
          preferences: preferences,
          permissionGranted: permission.valueOrNull!,
          activeReminderCount: active.valueOrNull!.length,
        ),
      );
    } on Object catch (error) {
      return Result<NotificationEngineStatus>.failure(
        UnknownFailure(
          message: 'Unable to load notification settings',
          cause: error,
        ),
      );
    }
  }

  Future<Result<NotificationSyncResult>> setEnabled(bool enabled) async {
    try {
      final current = await preferencesStore.load();
      if (!enabled) {
        final disabled = current.copyWith(enabled: false);
        await preferencesStore.save(disabled);
        return _reconcile(preferences: disabled, permissionGranted: false);
      }
      final permission = await permissionManager.requestPermission();
      if (permission.isFailure) {
        return Result<NotificationSyncResult>.failure(
          permission.failureOrNull!,
        );
      }
      final granted = permission.valueOrNull!;
      final updated = current.copyWith(enabled: granted);
      await preferencesStore.save(updated);
      return _reconcile(preferences: updated, permissionGranted: granted);
    } on Object catch (error) {
      return Result<NotificationSyncResult>.failure(
        UnknownFailure(
          message: 'Unable to update notification settings',
          cause: error,
        ),
      );
    }
  }

  Future<Result<NotificationSyncResult>> updateQuietHours({
    required int startHour,
    required int endHour,
  }) async {
    if (startHour < 0 || startHour > 23 || endHour < 0 || endHour > 23) {
      return const Result<NotificationSyncResult>.failure(
        ValidationFailure(message: 'Quiet-hour values must be from 0 to 23'),
      );
    }
    try {
      final current = await preferencesStore.load();
      await preferencesStore.save(
        current.copyWith(
          quietHours: QuietHours(startHour: startHour, endHour: endHour),
        ),
      );
      return reconcile();
    } on Object catch (error) {
      return Result<NotificationSyncResult>.failure(
        UnknownFailure(message: 'Unable to save quiet hours', cause: error),
      );
    }
  }

  Future<Result<NotificationSyncResult>> setPrivateLockScreenText(
    bool enabled,
  ) async {
    try {
      final current = await preferencesStore.load();
      await preferencesStore.save(
        current.copyWith(privateLockScreenText: enabled),
      );
      return reconcile();
    } on Object catch (error) {
      return Result<NotificationSyncResult>.failure(
        UnknownFailure(
          message: 'Unable to save notification privacy',
          cause: error,
        ),
      );
    }
  }

  Future<Result<NotificationSyncResult>> setKindEnabled(
    NotificationKind kind,
    bool enabled,
  ) async {
    try {
      final current = await preferencesStore.load();
      final kinds = Set<NotificationKind>.of(current.enabledKinds);
      enabled ? kinds.add(kind) : kinds.remove(kind);
      await preferencesStore.save(current.copyWith(enabledKinds: kinds));
      return reconcile();
    } on Object catch (error) {
      return Result<NotificationSyncResult>.failure(
        UnknownFailure(
          message: 'Unable to update reminder category',
          cause: error,
        ),
      );
    }
  }

  Future<Result<NotificationSyncResult>> reconcile() async {
    try {
      final preferences = await preferencesStore.load();
      if (!preferences.enabled) {
        return _reconcile(preferences: preferences, permissionGranted: false);
      }
      final permission = await permissionManager.areNotificationsEnabled();
      if (permission.isFailure) {
        return Result<NotificationSyncResult>.failure(
          permission.failureOrNull!,
        );
      }
      return _reconcile(
        preferences: preferences,
        permissionGranted: permission.valueOrNull!,
      );
    } on Object catch (error) {
      return Result<NotificationSyncResult>.failure(
        UnknownFailure(
          message: 'Unable to reconcile notifications',
          cause: error,
        ),
      );
    }
  }

  Future<Result<NotificationSyncResult>> _reconcile({
    required NotificationPreferences preferences,
    required bool permissionGranted,
  }) async {
    final existing = await repository.activeReminders();
    if (existing.isFailure) {
      return Result<NotificationSyncResult>.failure(existing.failureOrNull!);
    }
    if (!preferences.enabled || !permissionGranted) {
      final cancelled = await _cancel(existing.valueOrNull!);
      if (cancelled.isFailure) {
        return Result<NotificationSyncResult>.failure(cancelled.failureOrNull!);
      }
      return Result<NotificationSyncResult>.success(
        NotificationSyncResult(
          enabled: preferences.enabled,
          permissionGranted: permissionGranted,
          scheduledCount: 0,
          cancelledCount: cancelled.valueOrNull!,
        ),
      );
    }

    final initialized = await notificationService.initialize();
    if (initialized.isFailure) {
      return Result<NotificationSyncResult>.failure(initialized.failureOrNull!);
    }
    final now = clock().toLocal();
    NotificationScheduleContext context;
    try {
      context = await dataSource.load(now: now, horizonDays: horizonDays);
    } on Object catch (error) {
      return Result<NotificationSyncResult>.failure(
        DatabaseFailure(
          message: 'Unable to load notification schedule inputs',
          cause: error,
        ),
      );
    }
    final desired = scheduleEngine.generate(
      now: now,
      preferences: preferences,
      context: context,
    );
    final desiredIds = desired.map((item) => item.id).toSet();
    final stale = existing.valueOrNull!
        .where((item) => !desiredIds.contains(item.id))
        .toList(growable: false);
    final cancelled = await _cancel(stale);
    if (cancelled.isFailure) {
      return Result<NotificationSyncResult>.failure(cancelled.failureOrNull!);
    }

    var scheduledCount = 0;
    for (final reminder in desired) {
      final scheduled = await notificationService.schedule(reminder);
      if (scheduled.isFailure) {
        return Result<NotificationSyncResult>.failure(scheduled.failureOrNull!);
      }
      final saved = await repository.upsert(reminder);
      if (saved.isFailure) {
        await notificationService.cancel(reminder.id);
        return Result<NotificationSyncResult>.failure(saved.failureOrNull!);
      }
      scheduledCount++;
    }
    return Result<NotificationSyncResult>.success(
      NotificationSyncResult(
        enabled: true,
        permissionGranted: true,
        scheduledCount: scheduledCount,
        cancelledCount: cancelled.valueOrNull!,
      ),
    );
  }

  Future<Result<int>> _cancel(List<Reminder> reminders) async {
    var count = 0;
    for (final reminder in reminders) {
      final cancelled = await notificationService.cancel(reminder.id);
      if (cancelled.isFailure) {
        return Result<int>.failure(cancelled.failureOrNull!);
      }
      final disabled = await repository.disable(reminder.id);
      if (disabled.isFailure) {
        return Result<int>.failure(disabled.failureOrNull!);
      }
      count++;
    }
    return Result<int>.success(count);
  }
}

DateTime _now() => DateTime.now();
