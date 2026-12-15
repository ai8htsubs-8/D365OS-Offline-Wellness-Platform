import 'model_helpers.dart';

final class NutritionLogModel {
  const NutritionLogModel(this.values);

  final Map<String, Object?> values;

  factory NutritionLogModel.fromMap(Map<String, Object?> map) {
    return NutritionLogModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  NutritionLogModel copyWith(Map<String, Object?> updates) {
    return NutritionLogModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NutritionLogModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
