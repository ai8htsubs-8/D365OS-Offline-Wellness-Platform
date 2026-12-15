import 'model_helpers.dart';

final class HealthReadingModel {
  const HealthReadingModel(this.values);

  final Map<String, Object?> values;

  factory HealthReadingModel.fromMap(Map<String, Object?> map) {
    return HealthReadingModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  HealthReadingModel copyWith(Map<String, Object?> updates) {
    return HealthReadingModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HealthReadingModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
