import '../models/insight_models.dart';

final class InsightRecommendationGenerator {
  const InsightRecommendationGenerator();

  List<InsightRecommendation> recommendations(List<InsightPattern> patterns) {
    final items = <InsightRecommendation>[];
    var addedStable = false;
    for (final pattern in patterns) {
      switch (pattern.identifier) {
        case 'hydration_low_5_days':
          items.add(
            const InsightRecommendation(
              title: 'Hydration',
              message: 'Increase hydration.',
              category: InsightCategory.health,
              priority: 1,
            ),
          );
        case 'smoking_increasing':
          items.add(
            const InsightRecommendation(
              title: 'Smoking',
              message: 'Reduce smoking.',
              category: InsightCategory.smoking,
              priority: 1,
            ),
          );
        case 'sleep_declining':
          items.add(
            const InsightRecommendation(
              title: 'Sleep',
              message: 'Prioritize sleep.',
              category: InsightCategory.health,
              priority: 1,
            ),
          );
        case 'appearance_routines_missed':
          items.add(
            const InsightRecommendation(
              title: 'Appearance',
              message: 'Complete appearance routine.',
              category: InsightCategory.appearance,
              priority: 2,
            ),
          );
        case 'no_movement_trend':
          items.add(
            const InsightRecommendation(
              title: 'Movement',
              message: 'Increase walking.',
              category: InsightCategory.exercise,
              priority: 2,
            ),
          );
        case 'recovery_consistently_low':
        case 'recovery_improving':
          items.add(
            const InsightRecommendation(
              title: 'Recovery',
              message: 'Recover before intense workout.',
              category: InsightCategory.recovery,
              priority: 2,
            ),
          );
        case 'transformation_plateau':
          items.add(
            const InsightRecommendation(
              title: 'Transformation',
              message: 'Tighten the weakest daily foundation.',
              category: InsightCategory.transformation,
              priority: 3,
            ),
          );
        default:
          if (!addedStable && pattern.trend == InsightTrend.improving) {
            addedStable = true;
            items.add(
              InsightRecommendation(
                title: _title(pattern.category),
                message: 'Maintain the improving trend.',
                category: pattern.category,
                priority: 4,
              ),
            );
          }
      }
    }
    if (items.isEmpty) {
      items.add(
        const InsightRecommendation(
          title: 'Consistency',
          message: 'Maintain the current execution rhythm.',
          category: InsightCategory.consistency,
          priority: 5,
        ),
      );
    }
    return List<InsightRecommendation>.unmodifiable(_dedupe(items).take(6));
  }

  List<InsightRecommendation> _dedupe(List<InsightRecommendation> items) {
    final seen = <String>{};
    final result = <InsightRecommendation>[];
    for (final item in items) {
      final key = '${item.title}:${item.message}';
      if (seen.add(key)) {
        result.add(item);
      }
    }
    result.sort((left, right) => left.priority.compareTo(right.priority));
    return result;
  }

  String _title(InsightCategory category) {
    final value = category.name;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }
}

final class InsightWarningGenerator {
  const InsightWarningGenerator();

  List<InsightWarning> warnings(List<InsightPattern> patterns) {
    final items = <InsightWarning>[];
    for (final pattern in patterns) {
      switch (pattern.identifier) {
        case 'transformation_plateau':
          items.add(
            const InsightWarning(
              title: 'Transformation',
              message: 'Transformation plateau detected.',
              category: InsightCategory.transformation,
              severity: InsightSeverity.medium,
            ),
          );
        case 'smoking_increasing':
          items.add(
            const InsightWarning(
              title: 'Smoking',
              message: 'Smoking trend worsening.',
              category: InsightCategory.smoking,
              severity: InsightSeverity.high,
            ),
          );
        case 'recovery_consistently_low':
          items.add(
            const InsightWarning(
              title: 'Recovery',
              message: 'Recovery consistently low.',
              category: InsightCategory.recovery,
              severity: InsightSeverity.high,
            ),
          );
        case 'appearance_routines_missed':
          items.add(
            const InsightWarning(
              title: 'Appearance',
              message: 'Repeated missed appearance routines.',
              category: InsightCategory.appearance,
              severity: InsightSeverity.medium,
            ),
          );
        case 'no_movement_trend':
          items.add(
            const InsightWarning(
              title: 'Movement',
              message: 'No movement trend.',
              category: InsightCategory.exercise,
              severity: InsightSeverity.medium,
            ),
          );
        case 'hydration_low_5_days':
          items.add(
            const InsightWarning(
              title: 'Hydration',
              message: 'Hydration has remained below target.',
              category: InsightCategory.health,
              severity: InsightSeverity.high,
            ),
          );
      }
    }
    return List<InsightWarning>.unmodifiable(items.take(6));
  }
}
