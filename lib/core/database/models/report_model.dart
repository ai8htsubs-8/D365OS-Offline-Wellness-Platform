import 'model_helpers.dart';

final class ReportModel {
  const ReportModel(this.values);

  final Map<String, Object?> values;

  factory ReportModel.fromMap(Map<String, Object?> map) {
    return ReportModel(Map<String, Object?>.unmodifiable(map));
  }

  Map<String, Object?> toMap() => Map<String, Object?>.from(values);

  ReportModel copyWith(Map<String, Object?> updates) {
    return ReportModel(
      Map<String, Object?>.unmodifiable(<String, Object?>{
        ...values,
        ...updates,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReportModel && mapEquals(other.values, values);

  @override
  int get hashCode => mapHash(values);
}
