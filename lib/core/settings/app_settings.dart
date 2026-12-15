import 'package:flutter/material.dart';

final class AppSettings {
  const AppSettings({
    required this.appearance,
    required this.notifications,
    required this.security,
    required this.health,
    required this.backup,
    required this.developer,
  });

  factory AppSettings.defaults() {
    return const AppSettings(
      appearance: AppearanceSettings(),
      notifications: NotificationSettings(),
      security: SecuritySettings(),
      health: HealthSettings(),
      backup: BackupSettings(),
      developer: DeveloperSettings(),
    );
  }

  final AppearanceSettings appearance;
  final NotificationSettings notifications;
  final SecuritySettings security;
  final HealthSettings health;
  final BackupSettings backup;
  final DeveloperSettings developer;

  AppSettings copyWith({
    AppearanceSettings? appearance,
    NotificationSettings? notifications,
    SecuritySettings? security,
    HealthSettings? health,
    BackupSettings? backup,
    DeveloperSettings? developer,
  }) {
    return AppSettings(
      appearance: appearance ?? this.appearance,
      notifications: notifications ?? this.notifications,
      security: security ?? this.security,
      health: health ?? this.health,
      backup: backup ?? this.backup,
      developer: developer ?? this.developer,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'appearance': appearance.toJson(),
      'notifications': notifications.toJson(),
      'security': security.toJson(),
      'health': health.toJson(),
      'backup': backup.toJson(),
      'developer': developer.toJson(),
    };
  }

  factory AppSettings.fromJson(Map<String, Object?> json) {
    return AppSettings(
      appearance: AppearanceSettings.fromJson(_map(json['appearance'])),
      notifications: NotificationSettings.fromJson(_map(json['notifications'])),
      security: SecuritySettings.fromJson(_map(json['security'])),
      health: HealthSettings.fromJson(_map(json['health'])),
      backup: BackupSettings.fromJson(_map(json['backup'])),
      developer: DeveloperSettings.fromJson(_map(json['developer'])),
    );
  }
}

final class AppearanceSettings {
  const AppearanceSettings({
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = false,
  });

  final ThemeMode themeMode;
  final bool useDynamicColor;

  Map<String, Object?> toJson() => <String, Object?>{
    'themeMode': themeMode.name,
    'useDynamicColor': useDynamicColor,
  };

  factory AppearanceSettings.fromJson(Map<String, Object?> json) {
    return AppearanceSettings(
      themeMode: _themeMode(json['themeMode'] as String?),
      useDynamicColor: json['useDynamicColor'] as bool? ?? false,
    );
  }
}

final class NotificationSettings {
  const NotificationSettings({
    this.enabled = false,
    this.privateLockScreenText = true,
    this.quietStartHour = 22,
    this.quietEndHour = 6,
  });

  final bool enabled;
  final bool privateLockScreenText;
  final int quietStartHour;
  final int quietEndHour;

  Map<String, Object?> toJson() => <String, Object?>{
    'enabled': enabled,
    'privateLockScreenText': privateLockScreenText,
    'quietStartHour': quietStartHour,
    'quietEndHour': quietEndHour,
  };

  factory NotificationSettings.fromJson(Map<String, Object?> json) {
    return NotificationSettings(
      enabled: json['enabled'] as bool? ?? false,
      privateLockScreenText: json['privateLockScreenText'] as bool? ?? true,
      quietStartHour: json['quietStartHour'] as int? ?? 22,
      quietEndHour: json['quietEndHour'] as int? ?? 6,
    );
  }
}

final class SecuritySettings {
  const SecuritySettings({
    this.autoLockEnabled = true,
    this.autoLockAfter = const Duration(minutes: 5),
    this.biometricEnabled = false,
  });

  final bool autoLockEnabled;
  final Duration autoLockAfter;
  final bool biometricEnabled;

  Map<String, Object?> toJson() => <String, Object?>{
    'autoLockEnabled': autoLockEnabled,
    'autoLockAfterSeconds': autoLockAfter.inSeconds,
    'biometricEnabled': biometricEnabled,
  };

  factory SecuritySettings.fromJson(Map<String, Object?> json) {
    return SecuritySettings(
      autoLockEnabled: json['autoLockEnabled'] as bool? ?? true,
      autoLockAfter: Duration(
        seconds: json['autoLockAfterSeconds'] as int? ?? 300,
      ),
      biometricEnabled: json['biometricEnabled'] as bool? ?? false,
    );
  }
}

final class HealthSettings {
  const HealthSettings({
    this.manualEntryEnabled = true,
    this.healthConnectEnabled = false,
    this.wearableEnabled = false,
  });

  final bool manualEntryEnabled;
  final bool healthConnectEnabled;
  final bool wearableEnabled;

  Map<String, Object?> toJson() => <String, Object?>{
    'manualEntryEnabled': manualEntryEnabled,
    'healthConnectEnabled': healthConnectEnabled,
    'wearableEnabled': wearableEnabled,
  };

  factory HealthSettings.fromJson(Map<String, Object?> json) {
    return HealthSettings(
      manualEntryEnabled: json['manualEntryEnabled'] as bool? ?? true,
      healthConnectEnabled: json['healthConnectEnabled'] as bool? ?? false,
      wearableEnabled: json['wearableEnabled'] as bool? ?? false,
    );
  }
}

final class BackupSettings {
  const BackupSettings({
    this.localBackupsEnabled = true,
    this.includeLogs = false,
  });

  final bool localBackupsEnabled;
  final bool includeLogs;

  Map<String, Object?> toJson() => <String, Object?>{
    'localBackupsEnabled': localBackupsEnabled,
    'includeLogs': includeLogs,
  };

  factory BackupSettings.fromJson(Map<String, Object?> json) {
    return BackupSettings(
      localBackupsEnabled: json['localBackupsEnabled'] as bool? ?? true,
      includeLogs: json['includeLogs'] as bool? ?? false,
    );
  }
}

final class DeveloperSettings {
  const DeveloperSettings({
    this.verboseLogging = false,
    this.showDiagnostics = false,
  });

  final bool verboseLogging;
  final bool showDiagnostics;

  Map<String, Object?> toJson() => <String, Object?>{
    'verboseLogging': verboseLogging,
    'showDiagnostics': showDiagnostics,
  };

  factory DeveloperSettings.fromJson(Map<String, Object?> json) {
    return DeveloperSettings(
      verboseLogging: json['verboseLogging'] as bool? ?? false,
      showDiagnostics: json['showDiagnostics'] as bool? ?? false,
    );
  }
}

ThemeMode _themeMode(String? value) {
  return ThemeMode.values.firstWhere(
    (mode) => mode.name == value,
    orElse: () => ThemeMode.system,
  );
}

Map<String, Object?> _map(Object? value) {
  if (value is Map<String, Object?>) {
    return value;
  }
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return const <String, Object?>{};
}
