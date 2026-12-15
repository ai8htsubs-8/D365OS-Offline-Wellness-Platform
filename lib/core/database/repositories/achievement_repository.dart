import '../models/achievement_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class AchievementRepositoryContract {
  Future<AchievementModel> create(AchievementModel model);
  Future<List<AchievementModel>> list();
}

final class AchievementRepository extends SqliteRepositoryBase<AchievementModel>
    implements AchievementRepositoryContract {
  AchievementRepository(super.db)
    : super(tableName: 'achievements', fromMap: AchievementModel.fromMap);

  @override
  Future<AchievementModel> create(AchievementModel model) =>
      insert(model.toMap());

  @override
  Future<List<AchievementModel>> list() =>
      queryAll(orderBy: 'achievement_key ASC');
}
