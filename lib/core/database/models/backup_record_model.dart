import 'model_helpers.dart';

final class BackupRecordModel {
  const BackupRecordModel(this.values);

  final Map<String, Object?> values;

  factory BackupRecordModel.fromMap(Map<String, Object?> map) {
    return BackupRecordModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  BackupRecordModel copyWith(Map<String, Object?> updates) {
    return BackupRecordModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BackupRecordModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
