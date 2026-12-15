import 'model_helpers.dart';

final class SleepLogModel {
  const SleepLogModel(this.values);

  final Map<String, Object?> values;

  factory SleepLogModel.fromMap(Map<String, Object?> map) {
    return SleepLogModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  SleepLogModel copyWith(Map<String, Object?> updates) {
    return SleepLogModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SleepLogModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
