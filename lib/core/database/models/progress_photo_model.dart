import 'model_helpers.dart';

final class ProgressPhotoModel {
  const ProgressPhotoModel(this.values);

  final Map<String, Object?> values;

  factory ProgressPhotoModel.fromMap(Map<String, Object?> map) {
    return ProgressPhotoModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  ProgressPhotoModel copyWith(Map<String, Object?> updates) {
    return ProgressPhotoModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ProgressPhotoModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
