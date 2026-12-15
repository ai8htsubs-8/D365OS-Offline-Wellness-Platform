import '../models/reporting_models.dart';

final class ReportingValidator {
  const ReportingValidator();

  void validateRange({
    required ReportingPeriod period,
    required DateTime start,
    required DateTime end,
  }) {
    final normalizedStart = DateTime.utc(start.year, start.month, start.day);
    final normalizedEnd = DateTime.utc(end.year, end.month, end.day);
    if (normalizedEnd.isBefore(normalizedStart)) {
      throw ArgumentError('Report end date cannot precede start date.');
    }
    final inclusiveDays = normalizedEnd.difference(normalizedStart).inDays + 1;
    if (inclusiveDays != period.days || inclusiveDays > 30) {
      throw ArgumentError(
        'Report range must match the selected bounded period.',
      );
    }
  }
}
