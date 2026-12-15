import '../models/sleep_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class SleepLogRepositoryContract {
  Future<SleepLogModel> create(SleepLogModel model);
  Future<SleepLogModel?> getById(int id, {bool includeDeleted});
  Future<List<SleepLogModel>> getByDate(String localDate);
  Future<List<SleepLogModel>> getRange(String startDate, String endDate);
  Future<List<SleepLogModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class SleepLogRepository extends SqliteRepositoryBase<SleepLogModel>
    implements SleepLogRepositoryContract {
  SleepLogRepository(super.db)
    : super(tableName: 'sleep_logs', fromMap: SleepLogModel.fromMap);

  @override
  Future<SleepLogModel> create(SleepLogModel model) => insert(model.toMap());

  Future<SleepLogModel> update(SleepLogModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update sleep_logs row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<SleepLogModel>> getByDate(String localDate) {
    return queryAll(
      where: 'sleep_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'sleep_date ASC, id ASC',
    );
  }

  @override
  Future<List<SleepLogModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'sleep_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'sleep_date ASC, id ASC',
    );
  }

  @override
  Future<List<SleepLogModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
