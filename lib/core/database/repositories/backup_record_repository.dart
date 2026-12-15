import '../models/backup_record_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class BackupRecordRepositoryContract {
  Future<BackupRecordModel> create(BackupRecordModel model);
  Future<BackupRecordModel?> getById(int id, {bool includeDeleted});
  Future<List<BackupRecordModel>> getByDate(String localDate);
  Future<List<BackupRecordModel>> getRange(String startDate, String endDate);
  Future<List<BackupRecordModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class BackupRecordRepository
    extends SqliteRepositoryBase<BackupRecordModel>
    implements BackupRecordRepositoryContract {
  BackupRecordRepository(super.db)
    : super(tableName: 'backup_records', fromMap: BackupRecordModel.fromMap);

  @override
  Future<BackupRecordModel> create(BackupRecordModel model) =>
      insert(model.toMap());

  Future<BackupRecordModel> update(BackupRecordModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update backup_records row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<BackupRecordModel>> getByDate(String localDate) {
    return queryAll(
      where: 'created_at = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'created_at ASC, id ASC',
    );
  }

  @override
  Future<List<BackupRecordModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'created_at BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'created_at ASC, id ASC',
    );
  }

  @override
  Future<List<BackupRecordModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
