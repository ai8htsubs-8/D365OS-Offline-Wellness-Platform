import 'model_helpers.dart';

final class ScalpCareLogModel {
  const ScalpCareLogModel(this.values);

  final Map<String, Object?> values;

  factory ScalpCareLogModel.fromMap(Map<String, Object?> map) {
    return ScalpCareLogModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  ScalpCareLogModel copyWith(Map<String, Object?> updates) {
    return ScalpCareLogModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ScalpCareLogModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
