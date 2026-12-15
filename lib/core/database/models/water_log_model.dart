import 'model_helpers.dart';

final class WaterLogModel {
  const WaterLogModel(this.values);

  final Map<String, Object?> values;

  factory WaterLogModel.fromMap(Map<String, Object?> map) {
    return WaterLogModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  WaterLogModel copyWith(Map<String, Object?> updates) {
    return WaterLogModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WaterLogModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
