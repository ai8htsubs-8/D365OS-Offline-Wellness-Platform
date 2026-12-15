import '../models/insight_models.dart';

final class InsightSummaryGenerator {
  const InsightSummaryGenerator();

  InsightSummary summary({
    required String localDate,
    required InsightTrend sevenDayTrend,
    required InsightTrend thirtyDayTrend,
    required int currentStreak,
    required List<InsightPattern> patterns,
  }) {
    return InsightSummary(
      localDate: localDate,
      sevenDayTrend: sevenDayTrend,
      thirtyDayTrend: thirtyDayTrend,
      currentStreak: currentStreak,
      message: _message(sevenDayTrend, patterns),
    );
  }

  String _message(InsightTrend trend, List<InsightPattern> patterns) {
    if (patterns.any((item) => item.identifier == 'hydration_low_5_days')) {
      return 'Hydration has remained below target over the past week.';
    }
    if (patterns.any((item) => item.identifier == 'recovery_improving')) {
      return 'Recovery has improved over the past week.';
    }
    if (patterns.any((item) => item.identifier == 'sleep_declining')) {
      return 'Sleep is declining across recent days.';
    }
    if (patterns.any(
      (item) => item.identifier == 'workout_adherence_improving',
    )) {
      return 'Workout adherence is above target.';
    }
    return switch (trend) {
      InsightTrend.improving => 'Core execution signals are improving.',
      InsightTrend.declining => 'Core execution signals are declining.',
      InsightTrend.stable => 'Core execution signals are stable.',
    };
  }
}
