import '../models/progress_photo_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class ProgressPhotoRepositoryContract {
  Future<ProgressPhotoModel> create(ProgressPhotoModel model);
  Future<ProgressPhotoModel?> getById(int id, {bool includeDeleted});
  Future<List<ProgressPhotoModel>> getByDate(String localDate);
  Future<List<ProgressPhotoModel>> getRange(String startDate, String endDate);
  Future<List<ProgressPhotoModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class ProgressPhotoRepository
    extends SqliteRepositoryBase<ProgressPhotoModel>
    implements ProgressPhotoRepositoryContract {
  ProgressPhotoRepository(super.db)
    : super(tableName: 'progress_photos', fromMap: ProgressPhotoModel.fromMap);

  @override
  Future<ProgressPhotoModel> create(ProgressPhotoModel model) =>
      insert(model.toMap());

  Future<ProgressPhotoModel> update(ProgressPhotoModel model) {
    final id = model.toMap()['id'] as int?;
    if (id == null) {
      throw ArgumentError('Cannot update progress_photos row without an id');
    }
    return updateById(id, model.toMap());
  }

  @override
  Future<List<ProgressPhotoModel>> getByDate(String localDate) {
    return queryAll(
      where: 'photo_date = ?',
      whereArgs: <Object?>[localDate],
      orderBy: 'photo_date ASC, id ASC',
    );
  }

  @override
  Future<List<ProgressPhotoModel>> getRange(String startDate, String endDate) {
    return queryAll(
      where: 'photo_date BETWEEN ? AND ?',
      whereArgs: <Object?>[startDate, endDate],
      orderBy: 'photo_date ASC, id ASC',
    );
  }

  @override
  Future<List<ProgressPhotoModel>> list({bool includeDeleted = false}) =>
      includeDeleted
      ? queryAll(orderBy: 'id ASC')
      : queryAll(where: 'deleted_at IS NULL', orderBy: 'id ASC');
}
