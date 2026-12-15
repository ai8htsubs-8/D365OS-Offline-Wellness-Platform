import '../models/report_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class ReportRepositoryContract {
  Future<ReportModel> create(ReportModel model);
  Future<ReportModel?> getById(int id, {bool includeDeleted});
  Future<List<ReportModel>> getByDate(String localDate);
  Future<List<ReportModel>> getRange(String startDate, String endDate);
  Future<List<ReportModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class ReportRepository extends SqliteRepositoryBase<ReportModel>
    implements ReportRepositoryContract {
  ReportRepository(super.db)
    : super(tableName: 'reports', fromMap: ReportModel.fromMap);

  @override
  Future<ReportModel> create(ReportModel model) => insert(model.toMap());

  Future<ReportModel> update(ReportModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update reports row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<ReportModel>> getByDate(String localDate) {
    return queryAll(
      where: 'period_start = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'period_start ASC, id ASC',
    );
  }

  @override
  Future<List<ReportModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'period_start BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'period_start ASC, id ASC',
    );
  }

  @override
  Future<List<ReportModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
