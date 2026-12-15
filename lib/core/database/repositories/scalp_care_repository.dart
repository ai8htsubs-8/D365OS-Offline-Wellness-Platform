import '../models/scalp_care_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class ScalpCareRepositoryContract {
  Future<ScalpCareLogModel> create(ScalpCareLogModel model);
  Future<ScalpCareLogModel?> getById(int id, {bool includeDeleted});
  Future<List<ScalpCareLogModel>> getByDate(String localDate);
  Future<List<ScalpCareLogModel>> getRange(String startDate, String endDate);
  Future<List<ScalpCareLogModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class ScalpCareRepository extends SqliteRepositoryBase<ScalpCareLogModel>
    implements ScalpCareRepositoryContract {
  ScalpCareRepository(super.db)
    : super(tableName: 'scalp_care_logs', fromMap: ScalpCareLogModel.fromMap);

  @override
  Future<ScalpCareLogModel> create(ScalpCareLogModel model) =>
      insert(model.toMap());

  Future<ScalpCareLogModel> update(ScalpCareLogModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update scalp_care_logs row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<ScalpCareLogModel>> getByDate(String localDate) {
    return queryAll(
      where: 'log_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<ScalpCareLogModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<ScalpCareLogModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
