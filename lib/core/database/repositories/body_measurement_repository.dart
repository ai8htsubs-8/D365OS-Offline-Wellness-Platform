import '../models/body_measurement_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class BodyMeasurementRepositoryContract {
  Future<BodyMeasurementModel> create(BodyMeasurementModel model);
  Future<BodyMeasurementModel?> getById(int id, {bool includeDeleted});
  Future<List<BodyMeasurementModel>> getByDate(String localDate);
  Future<List<BodyMeasurementModel>> getRange(String startDate, String endDate);
  Future<List<BodyMeasurementModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class BodyMeasurementRepository
    extends SqliteRepositoryBase<BodyMeasurementModel>
    implements BodyMeasurementRepositoryContract {
  BodyMeasurementRepository(super.db)
    : super(
        tableName: 'body_measurements',
        fromMap: BodyMeasurementModel.fromMap,
      );

  @override
  Future<BodyMeasurementModel> create(BodyMeasurementModel model) =>
      insert(model.toMap());

  Future<BodyMeasurementModel> update(BodyMeasurementModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update body_measurements row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<BodyMeasurementModel>> getByDate(String localDate) {
    return queryAll(
      where: 'measurement_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'measurement_date ASC, id ASC',
    );
  }

  @override
  Future<List<BodyMeasurementModel>> getRange(
    String startDate,
    String endDate,
  ) {
    return queryAll(
      where: 'measurement_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'measurement_date ASC, id ASC',
    );
  }

  @override
  Future<List<BodyMeasurementModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
