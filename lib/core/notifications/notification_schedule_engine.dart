import '../database/enums/database_enums.dart';
import '../database/models/ritual_task_model.dart';
import '../profile/models/profile_models.dart';
import 'notification_data_source.dart';
import 'reminder.dart';

final class NotificationTemplate {
  const NotificationTemplate({
    required this.kind,
    required this.category,
    required this.priority,
    required this.title,
    required this.body,
  });

  final NotificationKind kind;
  final ReminderCategory category;
  final ReminderPriority priority;
  final String title;
  final String body;
}

final class NotificationTemplateCatalog {
  const NotificationTemplateCatalog();

  NotificationTemplate forKind(NotificationKind kind) {
    return switch (kind) {
      NotificationKind.morningRoutine => const NotificationTemplate(
        kind: NotificationKind.morningRoutine,
        category: ReminderCategory.ritual,
        priority: ReminderPriority.high,
        title: 'Morning routine',
        body: 'Review today\'s routine and choose your first action.',
      ),
      NotificationKind.hydration => const NotificationTemplate(
        kind: NotificationKind.hydration,
        category: ReminderCategory.water,
        priority: ReminderPriority.medium,
        title: 'Hydration check',
        body: 'Take a hydration break and log water when convenient.',
      ),
      NotificationKind.workout => const NotificationTemplate(
        kind: NotificationKind.workout,
        category: ReminderCategory.workout,
        priority: ReminderPriority.high,
        title: 'Workout reminder',
        body: 'A workout is planned. Open D365OS when you are ready.',
      ),
      NotificationKind.sleep => const NotificationTemplate(
        kind: NotificationKind.sleep,
        category: ReminderCategory.sleep,
        priority: ReminderPriority.high,
        title: 'Sleep routine',
        body: 'Begin your wind-down routine and protect your sleep window.',
      ),
      NotificationKind.smokingLog => const NotificationTemplate(
        kind: NotificationKind.smokingLog,
        category: ReminderCategory.smoking,
        priority: ReminderPriority.medium,
        title: 'Daily log reminder',
        body: 'Open D365OS to complete today\'s private log.',
      ),
      NotificationKind.recovery => const NotificationTemplate(
        kind: NotificationKind.recovery,
        category: ReminderCategory.task,
        priority: ReminderPriority.medium,
        title: 'Recovery check',
        body: 'Review recovery readiness before setting today\'s pace.',
      ),
      NotificationKind.appearance => const NotificationTemplate(
        kind: NotificationKind.appearance,
        category: ReminderCategory.grooming,
        priority: ReminderPriority.low,
        title: 'Appearance routine',
        body: 'An appearance task is planned for today.',
      ),
      NotificationKind.progressPhoto => const NotificationTemplate(
        kind: NotificationKind.progressPhoto,
        category: ReminderCategory.progress,
        priority: ReminderPriority.low,
        title: 'Progress photo due',
        body:
            'Capture a private progress photo when conditions are consistent.',
      ),
      NotificationKind.measurement => const NotificationTemplate(
        kind: NotificationKind.measurement,
        category: ReminderCategory.measurements,
        priority: ReminderPriority.low,
        title: 'Measurement check',
        body: 'Record your scheduled measurements when convenient.',
      ),
      NotificationKind.missedTask => const NotificationTemplate(
        kind: NotificationKind.missedTask,
        category: ReminderCategory.task,
        priority: ReminderPriority.high,
        title: 'Task check',
        body: 'Review unfinished tasks before closing the day.',
      ),
    };
  }
}

final class NotificationScheduleEngine {
  const NotificationScheduleEngine({
    this.templates = const NotificationTemplateCatalog(),
  });

  final NotificationTemplateCatalog templates;

  List<Reminder> generate({
    required DateTime now,
    required NotificationPreferences preferences,
    required NotificationScheduleContext context,
  }) {
    if (!preferences.enabled) {
      return const <Reminder>[];
    }
    final reminders = <String, Reminder>{};
    final tasksByDate = <String, List<RitualTaskModel>>{};
    for (final task in context.tasks) {
      tasksByDate
          .putIfAbsent(task.taskDate, () => <RitualTaskModel>[])
          .add(task);
    }

    for (var offset = 0; offset < 7; offset++) {
      final day = context.startDate.add(Duration(days: offset));
      if (day.isAfter(context.endDate)) {
        break;
      }
      final date = _dateLabel(day);
      final dayTasks = tasksByDate[date] ?? const <RitualTaskModel>[];
      _add(
        reminders,
        now: now,
        context: context,
        preferences: preferences,
        kind: NotificationKind.morningRoutine,
        date: day,
        hour: 6,
        minute: 30,
        slot: 'morning',
      );
      if (context.waterTargetMl > 0) {
        for (final hour in const <int>[9, 12, 15, 18]) {
          _add(
            reminders,
            now: now,
            context: context,
            preferences: preferences,
            kind: NotificationKind.hydration,
            date: day,
            hour: hour,
            minute: 0,
            slot: hour.toString().padLeft(2, '0'),
          );
        }
      }
      _add(
        reminders,
        now: now,
        context: context,
        preferences: preferences,
        kind: NotificationKind.recovery,
        date: day,
        hour: 7,
        minute: 0,
        slot: 'readiness',
      );
      _add(
        reminders,
        now: now,
        context: context,
        preferences: preferences,
        kind: NotificationKind.sleep,
        date: day,
        hour: 21,
        minute: 30,
        slot: 'wind_down',
      );
      if (context.smokingTrackingEnabled) {
        _add(
          reminders,
          now: now,
          context: context,
          preferences: preferences,
          kind: NotificationKind.smokingLog,
          date: day,
          hour: 20,
          minute: 0,
          slot: 'daily_log',
        );
      }
      if (dayTasks.any((task) => task.category == TaskCategory.fitness)) {
        _add(
          reminders,
          now: now,
          context: context,
          preferences: preferences,
          kind: NotificationKind.workout,
          date: day,
          hour: 17,
          minute: 30,
          slot: 'planned',
        );
      }
      if (dayTasks.any(
        (task) =>
            task.category == TaskCategory.grooming ||
            task.category == TaskCategory.scalp,
      )) {
        _add(
          reminders,
          now: now,
          context: context,
          preferences: preferences,
          kind: NotificationKind.appearance,
          date: day,
          hour: 8,
          minute: 0,
          slot: 'planned',
        );
      }
      if (dayTasks.any((task) => task.status == TaskStatus.pending)) {
        _add(
          reminders,
          now: now,
          context: context,
          preferences: preferences,
          kind: NotificationKind.missedTask,
          date: day,
          hour: 19,
          minute: 30,
          slot: 'unfinished',
        );
      }
    }

    _addIntervalReminders(
      reminders,
      now: now,
      context: context,
      preferences: preferences,
      kind: NotificationKind.progressPhoto,
      lastDate: context.lastProgressPhotoDate,
      intervalDays: context.progressPhotoIntervalDays,
      hour: 8,
      minute: 30,
    );
    _addIntervalReminders(
      reminders,
      now: now,
      context: context,
      preferences: preferences,
      kind: NotificationKind.measurement,
      lastDate: context.lastMeasurementDate,
      intervalDays: context.measurementIntervalDays,
      hour: 8,
      minute: 45,
    );

    final result = reminders.values.toList()
      ..sort((left, right) => left.scheduledAt.compareTo(right.scheduledAt));
    return List<Reminder>.unmodifiable(result);
  }

  void _addIntervalReminders(
    Map<String, Reminder> reminders, {
    required DateTime now,
    required NotificationScheduleContext context,
    required NotificationPreferences preferences,
    required NotificationKind kind,
    required DateTime? lastDate,
    required int intervalDays,
    required int hour,
    required int minute,
  }) {
    var due = lastDate == null
        ? context.startDate
        : _dateOnly(lastDate).add(Duration(days: intervalDays));
    while (due.isBefore(context.startDate)) {
      due = due.add(Duration(days: intervalDays));
    }
    while (!due.isAfter(context.endDate)) {
      _add(
        reminders,
        now: now,
        context: context,
        preferences: preferences,
        kind: kind,
        date: due,
        hour: hour,
        minute: minute,
        slot: 'due',
      );
      due = due.add(Duration(days: intervalDays));
    }
  }

  void _add(
    Map<String, Reminder> reminders, {
    required DateTime now,
    required NotificationScheduleContext context,
    required NotificationPreferences preferences,
    required NotificationKind kind,
    required DateTime date,
    required int hour,
    required int minute,
    required String slot,
  }) {
    if (!preferences.allows(kind) ||
        !_profileAllows(kind, context.personalization)) {
      return;
    }
    final intended = _at(date, hour, minute);
    final scheduled = preferences.quietHours.adjust(intended);
    final horizonEnd = _at(context.endDate, 23, 59);
    if (!scheduled.isAfter(now) || scheduled.isAfter(horizonEnd)) {
      return;
    }
    final template = templates.forKind(kind);
    final privateText = preferences.privateLockScreenText;
    final id = 'm19:${kind.name}:${_dateLabel(date)}:$slot';
    reminders[id] = Reminder(
      id: id,
      kind: kind,
      category: template.category,
      priority: template.priority,
      scheduledAt: scheduled,
      policy: ReminderPolicy.active(),
      title: privateText ? 'D365OS reminder' : template.title,
      body: privateText
          ? 'Open D365OS to review your next action.'
          : template.body,
      metadata: <String, Object?>{
        'engine': 'notification_engine',
        'private': privateText,
        'kind': kind.name,
      },
    );
  }
}

DateTime _dateOnly(DateTime value) {
  return value.isUtc
      ? DateTime.utc(value.year, value.month, value.day)
      : DateTime(value.year, value.month, value.day);
}

DateTime _at(DateTime date, int hour, int minute) {
  return date.isUtc
      ? DateTime.utc(date.year, date.month, date.day, hour, minute)
      : DateTime(date.year, date.month, date.day, hour, minute);
}

String _dateLabel(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

bool _profileAllows(NotificationKind kind, PersonalizationContext? context) {
  if (context == null) return true;
  final category = switch (kind) {
    NotificationKind.morningRoutine => NotificationCategory.morningRoutine,
    NotificationKind.hydration => NotificationCategory.hydration,
    NotificationKind.workout => NotificationCategory.workout,
    NotificationKind.sleep => NotificationCategory.sleep,
    NotificationKind.smokingLog => NotificationCategory.smokingLog,
    NotificationKind.recovery => NotificationCategory.recovery,
    NotificationKind.appearance => NotificationCategory.appearance,
    NotificationKind.progressPhoto => NotificationCategory.progressPhoto,
    NotificationKind.measurement => NotificationCategory.measurement,
    NotificationKind.missedTask => NotificationCategory.missedTask,
  };
  if (!context.isNotificationEnabled(category)) return false;
  return switch (kind) {
    NotificationKind.smokingLog => context.isHealthEnabled(
      HealthModule.smoking,
    ),
    NotificationKind.hydration => context.isHealthEnabled(
      HealthModule.hydration,
    ),
    NotificationKind.sleep => context.isHealthEnabled(HealthModule.sleep),
    NotificationKind.workout => context.isHealthEnabled(HealthModule.workouts),
    NotificationKind.recovery => context.isHealthEnabled(HealthModule.recovery),
    NotificationKind.appearance => context.enabledAppearanceModules.isNotEmpty,
    NotificationKind.progressPhoto => context.isAppearanceEnabled(
      AppearanceModule.progressPhotos,
    ),
    NotificationKind.measurement => context.isHealthEnabled(
      HealthModule.measurements,
    ),
    _ => true,
  };
}
