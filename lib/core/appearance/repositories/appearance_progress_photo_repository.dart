import '../../database/models/model_helpers.dart';
import '../../database/models/progress_photo_model.dart';
import '../../database/repositories/progress_photo_repository.dart';
import '../models/appearance_models.dart';

final class AppearanceProgressPhotoRepository {
  const AppearanceProgressPhotoRepository(this.repository);

  final ProgressPhotoRepository repository;

  Future<AppearanceProgressPhoto> create(AppearanceProgressPhoto photo) async {
    final created = await repository.create(ProgressPhotoModel(photo.toMap()));
    return AppearanceProgressPhoto.fromMap(created.toMap());
  }

  Future<AppearanceProgressPhoto?> getById(int id) async {
    final model = await repository.getById(id);
    return model == null ? null : AppearanceProgressPhoto.fromMap(model.toMap());
  }

  Future<List<AppearanceProgressPhoto>> getByDate(String localDate) async {
    final photos = await repository.getByDate(localDate);
    return photos
        .where((model) => model.toMap()['deleted_at'] == null)
        .map((model) => AppearanceProgressPhoto.fromMap(model.toMap()))
        .toList(growable: false);
  }

  Future<AppearanceProgressPhoto> replace({
    required int id,
    required String filePath,
    String? notes,
  }) async {
    final existing = await repository.getById(id);
    if (existing == null) {
      throw ArgumentError('Progress photo metadata not found');
    }
    final updated = await repository.update(
      existing.copyWith(<String, Object?>{
        'file_path': filePath,
        'notes': notes ?? existing.toMap()['notes'],
        'updated_at': utcNowIso(),
      }),
    );
    return AppearanceProgressPhoto.fromMap(updated.toMap());
  }

  Future<void> delete(int id) => repository.delete(id);
}
