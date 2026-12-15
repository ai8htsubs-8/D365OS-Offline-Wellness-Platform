import '../models/model_helpers.dart';
import '../models/security_profile_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class SecurityProfileRepositoryContract {
  Future<SecurityProfileModel> create(SecurityProfileModel model);
  Future<SecurityProfileModel> save(SecurityProfileModel model);
  Future<SecurityProfileModel?> getActiveProfile();
  Future<SecurityProfileModel?> getById(int id, {bool includeDeleted});
  Future<List<SecurityProfileModel>> list({bool includeDeleted});
  Future<void> delete(int id);
}

final class SecurityProfileRepository
    extends SqliteRepositoryBase<SecurityProfileModel>
    implements SecurityProfileRepositoryContract {
  SecurityProfileRepository(super.db)
    : super(
        tableName: 'security_profile',
        fromMap: SecurityProfileModel.fromMap,
      );

  @override
  Future<SecurityProfileModel> create(SecurityProfileModel model) =>
      insert(model.toMap());

  @override
  Future<SecurityProfileModel> save(SecurityProfileModel model) async {
    final existing = await getActiveProfile();
    if (existing == null) {
      return create(model);
    }
    return updateById(
      existing.id!,
      model.copyWith(id: existing.id, updatedAt: utcNowIso()).toMap(),
    );
  }

  Future<SecurityProfileModel> update(SecurityProfileModel model) {
    final id = model.id;
    if (id == null) {
      throw ArgumentError('Cannot update security_profile row without an id');
    }
    return updateById(id, model.copyWith(updatedAt: utcNowIso()).toMap());
  }

  @override
  Future<SecurityProfileModel?> getActiveProfile() async {
    final rows = await db.query(
      'security_profile',
      orderBy: 'id ASC',
      limit: 1,
    );
    return rows.isEmpty ? null : SecurityProfileModel.fromMap(rows.single);
  }

  Future<List<SecurityProfileModel>> getByDate(String localDate) => list();

  Future<List<SecurityProfileModel>> getRange(
    String startDate,
    String endDate,
  ) => list();

  @override
  Future<List<SecurityProfileModel>> list({bool includeDeleted = false}) =>
      queryAll(orderBy: 'id ASC');
}
