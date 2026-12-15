enum ReminderCategory {
  ritual,
  task,
  workout,
  nutrition,
  water,
  sleep,
  measurements,
  progress,
  grooming,
  scalp,
  smoking,
  reports,
  settings,
  backup,
  watch,
  system,
}

enum NotificationKind {
  morningRoutine('Morning routine'),
  hydration('Hydration'),
  workout('Workout'),
  sleep('Sleep'),
  smokingLog('Smoking log'),
  recovery('Recovery'),
  appearance('Appearance'),
  progressPhoto('Progress photo'),
  measurement('Measurement'),
  missedTask('Missed task');

  const NotificationKind(this.label);

  final String label;
}

enum ReminderPriority {
  critical(0),
  high(1),
  medium(2),
  low(3);

  const ReminderPriority(this.rank);

  final int rank;
}

final class ReminderPolicy {
  const ReminderPolicy({required this.enabled, this.cooldown = Duration.zero});

  factory ReminderPolicy.active({Duration cooldown = Duration.zero}) {
    return ReminderPolicy(enabled: true, cooldown: cooldown);
  }

  factory ReminderPolicy.disabled() {
    return const ReminderPolicy(enabled: false);
  }

  final bool enabled;
  final Duration cooldown;
}

final class QuietHours {
  const QuietHours({this.startHour = 22, this.endHour = 6})
    : assert(startHour >= 0 && startHour <= 23),
      assert(endHour >= 0 && endHour <= 23);

  final int startHour;
  final int endHour;

  bool contains(DateTime value) {
    if (startHour == endHour) {
      return false;
    }
    return startHour < endHour
        ? value.hour >= startHour && value.hour < endHour
        : value.hour >= startHour || value.hour < endHour;
  }

  DateTime adjust(DateTime value) {
    if (!contains(value)) {
      return value;
    }
    final nextDay = startHour > endHour && value.hour >= startHour;
    final base = nextDay ? value.add(const Duration(days: 1)) : value;
    return value.isUtc
        ? DateTime.utc(base.year, base.month, base.day, endHour)
        : DateTime(base.year, base.month, base.day, endHour);
  }
}

final class NotificationPreferences {
  const NotificationPreferences({
    this.enabled = false,
    this.privateLockScreenText = true,
    this.quietHours = const QuietHours(),
    this.enabledKinds = const <NotificationKind>{...NotificationKind.values},
  });

  final bool enabled;
  final bool privateLockScreenText;
  final QuietHours quietHours;
  final Set<NotificationKind> enabledKinds;

  bool allows(NotificationKind kind) => enabled && enabledKinds.contains(kind);

  NotificationPreferences copyWith({
    bool? enabled,
    bool? privateLockScreenText,
    QuietHours? quietHours,
    Set<NotificationKind>? enabledKinds,
  }) {
    return NotificationPreferences(
      enabled: enabled ?? this.enabled,
      privateLockScreenText:
          privateLockScreenText ?? this.privateLockScreenText,
      quietHours: quietHours ?? this.quietHours,
      enabledKinds: enabledKinds ?? this.enabledKinds,
    );
  }
}

final class Reminder {
  const Reminder({
    required this.id,
    required this.category,
    required this.priority,
    required this.scheduledAt,
    required this.policy,
    this.kind,
    this.title = 'D365OS reminder',
    this.body = 'Open D365OS to review your next action.',
    this.metadata = const <String, Object?>{},
  });

  final String id;
  final ReminderCategory category;
  final ReminderPriority priority;
  final DateTime scheduledAt;
  final ReminderPolicy policy;
  final NotificationKind? kind;
  final String title;
  final String body;
  final Map<String, Object?> metadata;

  int get platformId {
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  bool isDue(DateTime now) {
    return policy.enabled && !scheduledAt.isAfter(now);
  }
}
