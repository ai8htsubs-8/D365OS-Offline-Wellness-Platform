import '../models/health_reading_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class HealthReadingRepositoryContract {
  Future<HealthReadingModel> create(HealthReadingModel model);
  Future<HealthReadingModel?> getById(int id, {bool includeDeleted});
  Future<List<HealthReadingModel>> getByDate(String localDate);
  Future<List<HealthReadingModel>> getRange(String startDate, String endDate);
  Future<List<HealthReadingModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class HealthReadingRepository
    extends SqliteRepositoryBase<HealthReadingModel>
    implements HealthReadingRepositoryContract {
  HealthReadingRepository(super.db)
    : super(tableName: 'health_readings', fromMap: HealthReadingModel.fromMap);

  @override
  Future<HealthReadingModel> create(HealthReadingModel model) =>
      insert(model.toMap());

  Future<HealthReadingModel> update(HealthReadingModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update health_readings row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<HealthReadingModel>> getByDate(String localDate) {
    return queryAll(
      where: 'reading_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'reading_date ASC, id ASC',
    );
  }

  @override
  Future<List<HealthReadingModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'reading_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'reading_date ASC, id ASC',
    );
  }

  @override
  Future<List<HealthReadingModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
