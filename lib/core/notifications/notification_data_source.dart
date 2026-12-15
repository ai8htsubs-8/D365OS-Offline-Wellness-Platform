import 'package:sqflite/sqflite.dart';

import '../database/models/ritual_task_model.dart';
import '../database/repositories/app_settings_repository.dart';
import '../database/repositories/ritual_task_repository.dart';
import '../profile/models/profile_models.dart';
import '../profile/repositories/user_profile_repository.dart';

final class NotificationScheduleContext {
  NotificationScheduleContext({
    required this.startDate,
    required this.endDate,
    required this.tasks,
    required this.waterTargetMl,
    required this.smokingTrackingEnabled,
    required this.progressPhotoIntervalDays,
    required this.measurementIntervalDays,
    this.lastProgressPhotoDate,
    this.lastMeasurementDate,
    this.personalization,
  });

  final DateTime startDate;
  final DateTime endDate;
  final List<RitualTaskModel> tasks;
  final int waterTargetMl;
  final bool smokingTrackingEnabled;
  final int progressPhotoIntervalDays;
  final int measurementIntervalDays;
  final DateTime? lastProgressPhotoDate;
  final DateTime? lastMeasurementDate;
  final PersonalizationContext? personalization;
}

abstract interface class NotificationDataSource {
  Future<NotificationScheduleContext> load({
    required DateTime now,
    required int horizonDays,
  });
}

final class DatabaseNotificationDataSource implements NotificationDataSource {
  const DatabaseNotificationDataSource({
    required this.db,
    required this.tasks,
    required this.settings,
    this.profileRepository,
  });

  final Database db;
  final RitualTaskRepository tasks;
  final AppSettingsRepository settings;
  final UserProfileRepository? profileRepository;

  @override
  Future<NotificationScheduleContext> load({
    required DateTime now,
    required int horizonDays,
  }) async {
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(Duration(days: horizonDays - 1));
    final taskRows = await tasks.getRange(_dateLabel(start), _dateLabel(end));
    return NotificationScheduleContext(
      startDate: start,
      endDate: end,
      tasks: taskRows,
      waterTargetMl: _positiveInt(
        await settings.getValue('water_target_ml'),
        fallback: 3000,
      ),
      smokingTrackingEnabled: _bool(
        await settings.getValue('smoking_tracking_enabled'),
        fallback: true,
      ),
      progressPhotoIntervalDays: _positiveInt(
        await settings.getValue('progress_photo_interval_days'),
        fallback: 30,
      ),
      personalization: await _personalization(),
      measurementIntervalDays: _positiveInt(
        await settings.getValue('measurement_interval_days'),
        fallback: 7,
      ),
      lastProgressPhotoDate: await _latestDate(
        table: 'progress_photos',
        column: 'photo_date',
        deletedColumn: 'deleted_at',
      ),
      lastMeasurementDate: await _latestDate(
        table: 'body_measurements',
        column: 'measurement_date',
      ),
    );
  }

  Future<PersonalizationContext?> _personalization() async {
    final profile = await profileRepository?.getActive();
    return profile == null ? null : PersonalizationContext(profile: profile);
  }

  Future<DateTime?> _latestDate({
    required String table,
    required String column,
    String? deletedColumn,
  }) async {
    final rows = await db.query(
      table,
      columns: <String>[column],
      where: deletedColumn == null ? null : '$deletedColumn IS NULL',
      orderBy: '$column DESC',
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return DateTime.tryParse(rows.single[column]! as String);
  }
}

int _positiveInt(String? value, {required int fallback}) {
  final parsed = int.tryParse(value ?? '');
  return parsed != null && parsed > 0 ? parsed : fallback;
}

bool _bool(String? value, {required bool fallback}) {
  return switch (value?.toLowerCase()) {
    'true' => true,
    'false' => false,
    _ => fallback,
  };
}

String _dateLabel(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
