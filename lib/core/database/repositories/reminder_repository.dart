import '../models/reminder_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class ReminderRepositoryContract {
  Future<ReminderModel> create(ReminderModel model);
  Future<ReminderModel?> getById(int id, {bool includeDeleted});
  Future<List<ReminderModel>> getByDate(String localDate);
  Future<List<ReminderModel>> getRange(String startDate, String endDate);
  Future<List<ReminderModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class ReminderRepository extends SqliteRepositoryBase<ReminderModel>
    implements ReminderRepositoryContract {
  ReminderRepository(super.db)
    : super(tableName: 'reminders', fromMap: ReminderModel.fromMap);

  @override
  Future<ReminderModel> create(ReminderModel model) => insert(model.toMap());

  Future<ReminderModel> update(ReminderModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update reminders row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<ReminderModel>> getByDate(String localDate) {
    return queryAll(
      where: 'scheduled_time = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'scheduled_time ASC, id ASC',
    );
  }

  @override
  Future<List<ReminderModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'scheduled_time BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'scheduled_time ASC, id ASC',
    );
  }

  @override
  Future<List<ReminderModel>> list({bool includeDeleted = false}) =>
      includeDeleted
      ? queryAll(orderBy: 'id ASC')
      : queryAll(where: 'deleted_at IS NULL', orderBy: 'id ASC');
}
