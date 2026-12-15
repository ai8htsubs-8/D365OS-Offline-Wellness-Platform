import '../database/repositories/app_settings_repository.dart';
import 'reminder.dart';

abstract interface class NotificationPreferencesStore {
  Future<NotificationPreferences> load();
  Future<void> save(NotificationPreferences preferences);
}

final class DatabaseNotificationPreferencesStore
    implements NotificationPreferencesStore {
  const DatabaseNotificationPreferencesStore(this.settings);

  static const String enabledKey = 'notifications_enabled';
  static const String privateTextKey = 'notification_private_lock_screen';
  static const String quietStartKey = 'notification_quiet_start_hour';
  static const String quietEndKey = 'notification_quiet_end_hour';
  static const String enabledKindsKey = 'notification_enabled_kinds';

  final AppSettingsRepository settings;

  @override
  Future<NotificationPreferences> load() async {
    final enabled = _bool(await settings.getValue(enabledKey), fallback: false);
    final privateText = _bool(
      await settings.getValue(privateTextKey),
      fallback: true,
    );
    final quietStart = _hour(
      await settings.getValue(quietStartKey),
      fallback: 22,
    );
    final quietEnd = _hour(await settings.getValue(quietEndKey), fallback: 6);
    final enabledKinds = _kinds(await settings.getValue(enabledKindsKey));
    return NotificationPreferences(
      enabled: enabled,
      privateLockScreenText: privateText,
      quietHours: QuietHours(startHour: quietStart, endHour: quietEnd),
      enabledKinds: enabledKinds,
    );
  }

  @override
  Future<void> save(NotificationPreferences preferences) async {
    await settings.setValue(
      enabledKey,
      preferences.enabled.toString(),
      valueType: 'bool',
    );
    await settings.setValue(
      privateTextKey,
      preferences.privateLockScreenText.toString(),
      valueType: 'bool',
    );
    await settings.setValue(
      quietStartKey,
      preferences.quietHours.startHour.toString(),
      valueType: 'int',
    );
    await settings.setValue(
      quietEndKey,
      preferences.quietHours.endHour.toString(),
      valueType: 'int',
    );
    final kinds = preferences.enabledKinds.map((item) => item.name).toList()
      ..sort();
    await settings.setValue(
      enabledKindsKey,
      kinds.isEmpty ? 'none' : kinds.join(','),
    );
  }
}

final class InMemoryNotificationPreferencesStore
    implements NotificationPreferencesStore {
  InMemoryNotificationPreferencesStore([
    NotificationPreferences preferences = const NotificationPreferences(),
  ]) : _preferences = preferences;

  NotificationPreferences _preferences;

  @override
  Future<NotificationPreferences> load() async => _preferences;

  @override
  Future<void> save(NotificationPreferences preferences) async {
    _preferences = preferences;
  }
}

bool _bool(String? value, {required bool fallback}) {
  return switch (value?.toLowerCase()) {
    'true' => true,
    'false' => false,
    _ => fallback,
  };
}

int _hour(String? value, {required int fallback}) {
  final parsed = int.tryParse(value ?? '');
  return parsed != null && parsed >= 0 && parsed <= 23 ? parsed : fallback;
}

Set<NotificationKind> _kinds(String? value) {
  if (value == null || value.trim().isEmpty) {
    return Set<NotificationKind>.of(NotificationKind.values);
  }
  if (value.trim().toLowerCase() == 'none') {
    return <NotificationKind>{};
  }
  final names = value.split(',').map((item) => item.trim()).toSet();
  return NotificationKind.values
      .where((item) => names.contains(item.name))
      .toSet();
}
