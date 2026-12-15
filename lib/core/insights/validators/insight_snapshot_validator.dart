import '../models/insight_models.dart';

final class InsightSnapshotValidator {
  const InsightSnapshotValidator();

  void validate(InsightSnapshot snapshot) {
    localDate(snapshot.localDate);
    if (snapshot.summary.localDate != snapshot.localDate) {
      throw ArgumentError('Insight summary date must match snapshot date.');
    }
  }

  void localDate(String value) {
    final valid = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value);
    if (!valid) {
      throw ArgumentError('Insight date must use yyyy-MM-dd.');
    }
  }
}
