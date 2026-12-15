import 'model_helpers.dart';

final class BodyMeasurementModel {
  const BodyMeasurementModel(this.values);

  final Map<String, Object?> values;

  factory BodyMeasurementModel.fromMap(Map<String, Object?> map) {
    return BodyMeasurementModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  BodyMeasurementModel copyWith(Map<String, Object?> updates) {
    return BodyMeasurementModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BodyMeasurementModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
