import '../models/daily_plan_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class DailyPlanRepositoryContract {
  Future<DailyPlanModel> create(DailyPlanModel model);
  Future<DailyPlanModel?> getById(int id, {bool includeDeleted});
  Future<DailyPlanModel?> getByDate(String localDate);
  Future<List<DailyPlanModel>> getRange(String startDate, String endDate);
  Future<List<DailyPlanModel>> list();
}

final class DailyPlanRepository extends SqliteRepositoryBase<DailyPlanModel>
    implements DailyPlanRepositoryContract {
  DailyPlanRepository(super.db)
    : super(tableName: 'daily_plans', fromMap: DailyPlanModel.fromMap);

  @override
  Future<DailyPlanModel> create(DailyPlanModel model) => insert(model.toMap());

  @override
  Future<DailyPlanModel?> getByDate(String localDate) async {
    final rows = await db.query(
      'daily_plans',
      where: 'plan_date = ?',
      whereArgs: <Object?>[localDate],
      limit: 1,
    );
    return rows.isEmpty ? null : DailyPlanModel.fromMap(rows.single);
  }

  @override
  Future<List<DailyPlanModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'plan_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'plan_date ASC',
    );
  }

  @override
  Future<List<DailyPlanModel>> list() => queryAll(orderBy: 'day_number ASC');
}
