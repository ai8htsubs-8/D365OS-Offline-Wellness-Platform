import '../models/step_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class StepLogRepositoryContract
    extends DateReadableRepository<StepLogModel> {}

final class StepLogRepository extends SqliteRepositoryBase<StepLogModel>
    implements StepLogRepositoryContract {
  StepLogRepository(super.db)
    : super(tableName: 'step_logs', fromMap: StepLogModel.fromMap);

  @override
  Future<StepLogModel> create(StepLogModel model) => insert(model.toMap());

  Future<StepLogModel> update(StepLogModel model) {
    final id = model.id;
    if (id == null) {
      throw ArgumentError('Cannot update step_logs row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<StepLogModel>> getByDate(String localDate) {
    return queryAll(
      where: 'log_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'id ASC',
    );
  }

  @override
  Future<List<StepLogModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<StepLogModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'log_date ASC, id ASC');
}
