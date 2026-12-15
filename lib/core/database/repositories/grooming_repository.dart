import '../models/grooming_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class GroomingRepositoryContract {
  Future<GroomingLogModel> create(GroomingLogModel model);
  Future<GroomingLogModel?> getById(int id, {bool includeDeleted});
  Future<List<GroomingLogModel>> getByDate(String localDate);
  Future<List<GroomingLogModel>> getRange(String startDate, String endDate);
  Future<List<GroomingLogModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class GroomingRepository extends SqliteRepositoryBase<GroomingLogModel>
    implements GroomingRepositoryContract {
  GroomingRepository(super.db)
    : super(tableName: 'grooming_logs', fromMap: GroomingLogModel.fromMap);

  @override
  Future<GroomingLogModel> create(GroomingLogModel model) =>
      insert(model.toMap());

  Future<GroomingLogModel> update(GroomingLogModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update grooming_logs row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<GroomingLogModel>> getByDate(String localDate) {
    return queryAll(
      where: 'log_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<GroomingLogModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<GroomingLogModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
