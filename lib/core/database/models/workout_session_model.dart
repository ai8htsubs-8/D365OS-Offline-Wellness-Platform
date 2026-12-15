import 'model_helpers.dart';

final class WorkoutSessionModel {
  const WorkoutSessionModel(this.values);

  final Map<String, Object?> values;

  factory WorkoutSessionModel.fromMap(Map<String, Object?> map) {
    return WorkoutSessionModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  WorkoutSessionModel copyWith(Map<String, Object?> updates) {
    return WorkoutSessionModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WorkoutSessionModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
