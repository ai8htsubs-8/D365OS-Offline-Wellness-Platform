import 'package:sqflite/sqflite.dart';

import '../enums/database_enums.dart';
import '../models/achievement_model.dart';
import '../models/daily_plan_model.dart';
import '../models/model_helpers.dart';
import '../repositories/app_settings_repository.dart';

final class DailyPlanPhase {
  const DailyPlanPhase({required this.phaseNumber, required this.name});

  final int phaseNumber;
  final String name;
}

final class DatabaseSeeder {
  const DatabaseSeeder(this.db);

  final Database db;

  static const Map<String, String> defaultSettings = <String, String>{
    'app_name': 'D365OS',
    'steps_target': '8000',
    'water_target_ml': '3000',
    'sleep_target_minutes': '420',
    'workout_days_per_week': '5',
    'buzz_cut_interval_days': '14',
    'beard_trim_interval_days': '7',
    'progress_photo_interval_days': '30',
    'measurement_interval_days': '7',
    'smoking_tracking_enabled': 'true',
    'health_connect_enabled': 'false',
    'notifications_enabled': 'false',
    'notification_private_lock_screen': 'true',
    'notification_quiet_start_hour': '22',
    'notification_quiet_end_hour': '6',
    'notification_enabled_kinds':
        'appearance,hydration,measurement,missedTask,morningRoutine,'
        'progressPhoto,recovery,sleep,smokingLog,workout',
  };

  static const List<String> defaultAchievementKeys = <String>[
    'first_day_completed',
    'seven_day_streak',
    'thirty_day_streak',
    'first_workout_completed',
    'first_10000_steps_day',
    'first_smoke_reduction_day',
    'first_month_completed',
  ];

  Future<void> seedDefaultSettings() async {
    final repository = AppSettingsRepository(db);
    for (final entry in defaultSettings.entries) {
      await repository.setValue(
        entry.key,
        entry.value,
        valueType: _valueType(entry.value),
      );
    }
  }

  Future<void> seedDefaultAchievements() async {
    final now = utcNowIso();
    for (final key in defaultAchievementKeys) {
      final model = AchievementModel(
        achievementKey: key,
        title: _titleForAchievement(key),
        description: 'Unlocks when $key is achieved.',
        progressValue: 0,
        targetValue: 1,
        createdAt: now,
        updatedAt: now,
      );
      await db.insert(
        'achievements',
        model.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<void> seedDailyPlans({required DateTime startDate}) async {
    for (var index = 0; index < 365; index++) {
      final dayNumber = index + 1;
      final phase = phaseForDay(dayNumber);
      final date = localDate(startDate.add(Duration(days: index)));
      final model = DailyPlanModel.create(
        planDate: date,
        phaseNumber: phase.phaseNumber,
        dayNumber: dayNumber,
        title: 'Day $dayNumber - ${phase.name}',
        focusArea: phase.name,
        status: DailyPlanStatus.planned,
      );
      await db.insert(
        'daily_plans',
        model.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  static DailyPlanPhase phaseForDay(int dayNumber) {
    if (dayNumber < 1 || dayNumber > 365) {
      throw RangeError.range(dayNumber, 1, 365, 'dayNumber');
    }
    if (dayNumber <= 30) {
      return const DailyPlanPhase(phaseNumber: 1, name: 'Foundation Reset');
    }
    if (dayNumber <= 90) {
      return const DailyPlanPhase(phaseNumber: 2, name: 'Discipline Build');
    }
    if (dayNumber <= 180) {
      return const DailyPlanPhase(phaseNumber: 3, name: 'Strength & Fat Loss');
    }
    if (dayNumber <= 270) {
      return const DailyPlanPhase(phaseNumber: 4, name: 'Performance Upgrade');
    }
    return const DailyPlanPhase(phaseNumber: 5, name: 'Maintenance & Identity');
  }

  String _valueType(String value) {
    if (value == 'true' || value == 'false') {
      return 'bool';
    }
    if (int.tryParse(value) != null) {
      return 'int';
    }
    return 'string';
  }

  String _titleForAchievement(String key) {
    return key
        .split('_')
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
