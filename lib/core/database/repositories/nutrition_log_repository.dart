import '../models/nutrition_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class NutritionLogRepositoryContract {
  Future<NutritionLogModel> create(NutritionLogModel model);
  Future<NutritionLogModel?> getById(int id, {bool includeDeleted});
  Future<List<NutritionLogModel>> getByDate(String localDate);
  Future<List<NutritionLogModel>> getRange(String startDate, String endDate);
  Future<List<NutritionLogModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class NutritionLogRepository
    extends SqliteRepositoryBase<NutritionLogModel>
    implements NutritionLogRepositoryContract {
  NutritionLogRepository(super.db)
    : super(tableName: 'nutrition_logs', fromMap: NutritionLogModel.fromMap);

  @override
  Future<NutritionLogModel> create(NutritionLogModel model) =>
      insert(model.toMap());

  Future<NutritionLogModel> update(NutritionLogModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update nutrition_logs row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<NutritionLogModel>> getByDate(String localDate) {
    return queryAll(
      where: 'log_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<NutritionLogModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'log_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'log_date ASC, id ASC',
    );
  }

  @override
  Future<List<NutritionLogModel>> list({bool includeDeleted = false}) =>
      includeDeleted
      ? queryAll(orderBy: 'id ASC')
      : queryAll(where: 'deleted_at IS NULL', orderBy: 'id ASC');
}
