import 'model_helpers.dart';

final class GroomingLogModel {
  const GroomingLogModel(this.values);

  final Map<String, Object?> values;

  factory GroomingLogModel.fromMap(Map<String, Object?> map) {
    return GroomingLogModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  GroomingLogModel copyWith(Map<String, Object?> updates) {
    return GroomingLogModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GroomingLogModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
