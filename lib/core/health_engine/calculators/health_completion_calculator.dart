import '../models/health_summary.dart';

final class HealthCompletionCalculator {
  const HealthCompletionCalculator();

  double completion(num value, num target) {
    if (target <= 0 || value <= 0) {
      return 0;
    }
    final ratio = value / target;
    return ratio > 1 ? 1 : ratio.toDouble();
  }

  double overall({
    required double movement,
    required double hydration,
    required double sleep,
    required bool smokingTracked,
  }) {
    final smoking = smokingTracked ? 1.0 : 0.0;
    return ((movement + hydration + sleep + smoking) / 4)
        .clamp(0, 1)
        .toDouble();
  }

  SmokingReductionSignal smokingSignal({int? previous, required int? current}) {
    if (current == null || previous == null) {
      return SmokingReductionSignal.noPreviousData;
    }
    if (current < previous) {
      return SmokingReductionSignal.lower;
    }
    if (current > previous) {
      return SmokingReductionSignal.higher;
    }
    return SmokingReductionSignal.same;
  }
}
