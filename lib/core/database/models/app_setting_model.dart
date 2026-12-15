final class AppSettingModel {
  const AppSettingModel({
    required this.key,
    required this.value,
    required this.valueType,
    required this.updatedAt,
  });

  final String key;
  final String value;
  final String valueType;
  final String updatedAt;

  factory AppSettingModel.fromMap(Map<String, Object?> map) {
    return AppSettingModel(
      key: map['key']! as String,
      value: map['value']! as String,
      valueType: map['value_type']! as String,
      updatedAt: map['updated_at']! as String,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
    'key': key,
    'value': value,
    'value_type': valueType,
    'updated_at': updatedAt,
  };

  AppSettingModel copyWith({
    String? key,
    String? value,
    String? valueType,
    String? updatedAt,
  }) {
    return AppSettingModel(
      key: key ?? this.key,
      value: value ?? this.value,
      valueType: valueType ?? this.valueType,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AppSettingModel &&
        other.key == key &&
        other.value == value &&
        other.valueType == valueType &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(key, value, valueType, updatedAt);
}
