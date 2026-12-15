import '../models/water_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class WaterLogRepositoryContract {
  Future<WaterLogModel> create(WaterLogModel model);
  Future<WaterLogModel?> getById(int id, {bool includeDeleted});
  Future<List<WaterLogModel>> getByDate(String localDate);
  Future<List<WaterLogModel>> getRange(String startDate, String endDate);
  Future<List<WaterLogModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class WaterLogRepository extends SqliteRepositoryBase<WaterLogModel>
    implements WaterLogRepositoryContract {
  WaterLogRepository(super.db)
    : super(tableName: 'water_logs', fromMap: WaterLogModel.fromMap);

  @override
  Future<WaterLogModel> create(WaterLogModel model) => insert(model.toMap());

  Future<WaterLogModel> update(WaterLogModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update water_logs row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<WaterLogModel>> getByDate(String localDate) {
    return queryAll(
      where: 'log_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<WaterLogModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<WaterLogModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
