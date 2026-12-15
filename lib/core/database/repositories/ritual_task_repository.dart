import '../models/model_helpers.dart';
import '../models/ritual_task_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class RitualTaskRepositoryContract
    extends DateReadableRepository<RitualTaskModel> {
  Future<RitualTaskModel> update(RitualTaskModel model);
  Future<void> softDelete(int id);
}

final class RitualTaskRepository extends SqliteRepositoryBase<RitualTaskModel>
    implements RitualTaskRepositoryContract {
  RitualTaskRepository(super.db)
    : super(tableName: 'ritual_tasks', fromMap: RitualTaskModel.fromMap);

  @override
  Future<RitualTaskModel> create(RitualTaskModel model) =>
      insert(model.toMap());

  @override
  Future<RitualTaskModel> update(RitualTaskModel model) {
    final id = model.id;
    if (id == null) {
      throw ArgumentError('Cannot update ritual task without an id');
    }
    return updateById(id, model.copyWith(updatedAt: utcNowIso()).toMap());
  }

  @override
  Future<List<RitualTaskModel>> getByDate(String localDate) {
    return queryAll(
      where: 'task_date = ? AND deleted_at IS NULL',
      whereArgs: <Object?>[localDate],
      orderBy: 'scheduled_time ASC, id ASC',
    );
  }

  @override
  Future<List<RitualTaskModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'task_date BETWEEN ? AND ? AND deleted_at IS NULL',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'task_date ASC, id ASC',
    );
  }

  @override
  Future<List<RitualTaskModel>> list({bool includeDeleted = false}) {
    return includeDeleted
        ? queryAll(orderBy: 'task_date ASC, id ASC')
        : queryAll(
            where: 'deleted_at IS NULL',
            orderBy: 'task_date ASC, id ASC',
          );
  }
}
