import '../models/smoking_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class SmokingRepositoryContract
    extends DateReadableRepository<SmokingLogModel> {}

final class SmokingLogRepository extends SqliteRepositoryBase<SmokingLogModel>
    implements SmokingRepositoryContract {
  SmokingLogRepository(super.db)
    : super(tableName: 'smoking_logs', fromMap: SmokingLogModel.fromMap);

  @override
  Future<SmokingLogModel> create(SmokingLogModel model) =>
      insert(model.toMap());

  Future<SmokingLogModel> update(SmokingLogModel model) {
    final id = model.id;
    if (id == null) {
      throw ArgumentError('Cannot update smoking_logs row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<SmokingLogModel>> getByDate(String localDate) {
    return queryAll(
      where: 'log_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'id ASC',
    );
  }

  @override
  Future<List<SmokingLogModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<SmokingLogModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'log_date ASC, id ASC');
}
