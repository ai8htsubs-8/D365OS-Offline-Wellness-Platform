import 'model_helpers.dart';

final class WorkoutExerciseModel {
  const WorkoutExerciseModel(this.values);

  final Map<String, Object?> values;

  factory WorkoutExerciseModel.fromMap(Map<String, Object?> map) {
    return WorkoutExerciseModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  WorkoutExerciseModel copyWith(Map<String, Object?> updates) {
    return WorkoutExerciseModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WorkoutExerciseModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
