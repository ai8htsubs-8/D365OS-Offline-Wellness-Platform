import '../models/insight_models.dart';

final class InsightsTrendCalculator {
  const InsightsTrendCalculator();

  InsightTrend direction(List<double> values, {double threshold = 5}) {
    final clean = values.where((item) => item.isFinite).toList(growable: false);
    if (clean.length < 2) {
      return InsightTrend.stable;
    }
    final delta = clean.last - clean.first;
    if (delta >= threshold) {
      return InsightTrend.improving;
    }
    if (delta <= -threshold) {
      return InsightTrend.declining;
    }
    return InsightTrend.stable;
  }

  int currentStreak(List<bool> values) {
    var streak = 0;
    for (final value in values.reversed) {
      if (!value) {
        break;
      }
      streak++;
    }
    return streak;
  }

  double average(List<double> values) {
    final clean = values.where((item) => item.isFinite).toList(growable: false);
    if (clean.isEmpty) {
      return 0;
    }
    return clean.fold<double>(0, (sum, item) => sum + item) / clean.length;
  }
}
