import '../models/workout_session_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class WorkoutRepositoryContract {
  Future<WorkoutSessionModel> create(WorkoutSessionModel model);
  Future<WorkoutSessionModel?> getById(int id, {bool includeDeleted});
  Future<List<WorkoutSessionModel>> getByDate(String localDate);
  Future<List<WorkoutSessionModel>> getRange(String startDate, String endDate);
  Future<List<WorkoutSessionModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class WorkoutRepository extends SqliteRepositoryBase<WorkoutSessionModel>
    implements WorkoutRepositoryContract {
  WorkoutRepository(super.db)
    : super(
        tableName: 'workout_sessions',
        fromMap: WorkoutSessionModel.fromMap,
      );

  @override
  Future<WorkoutSessionModel> create(WorkoutSessionModel model) =>
      insert(model.toMap());

  Future<WorkoutSessionModel> update(WorkoutSessionModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update workout_sessions row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<WorkoutSessionModel>> getByDate(String localDate) {
    return queryAll(
      where: 'session_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'session_date ASC, id ASC',
    );
  }

  @override
  Future<List<WorkoutSessionModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'session_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'session_date ASC, id ASC',
    );
  }

  @override
  Future<List<WorkoutSessionModel>> list({bool includeDeleted = false}) =>
      includeDeleted
      ? queryAll(orderBy: 'id ASC')
      : queryAll(where: 'deleted_at IS NULL', orderBy: 'id ASC');
}
