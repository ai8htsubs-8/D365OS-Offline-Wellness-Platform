import 'model_helpers.dart';

final class ReminderModel {
  const ReminderModel(this.values);

  final Map<String, Object?> values;

  factory ReminderModel.fromMap(Map<String, Object?> map) {
    return ReminderModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  ReminderModel copyWith(Map<String, Object?> updates) {
    return ReminderModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
