import 'package:sqflite/sqflite.dart';

import '../models/app_setting_model.dart';
import '../models/model_helpers.dart';

abstract interface class SettingsRepository {
  Future<void> setValue(String key, String value, {String valueType});
  Future<String?> getValue(String key);
  Future<List<AppSettingModel>> list();
}

final class AppSettingsRepository implements SettingsRepository {
  const AppSettingsRepository(this.db);

  final Database db;

  @override
  Future<void> setValue(
    String key,
    String value, {
    String valueType = 'string',
  }) async {
    await db.insert(
      'app_settings',
      AppSettingModel(
        key: key,
        value: value,
        valueType: valueType,
        updatedAt: utcNowIso(),
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<String?> getValue(String key) async {
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: <Object?>[key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single['value'] as String;
  }

  @override
  Future<List<AppSettingModel>> list() async {
    final rows = await db.query('app_settings', orderBy: 'key ASC');
    return rows.map(AppSettingModel.fromMap).toList(growable: false);
  }
}
