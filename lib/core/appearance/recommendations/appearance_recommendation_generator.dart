import '../models/appearance_models.dart';
import '../../profile/models/profile_models.dart';

final class AppearanceRecommendationGenerator {
  const AppearanceRecommendationGenerator();

  List<AppearanceRecommendation> recommendations({
    required AppearanceScore score,
    required BuzzCutSchedule buzzCutSchedule,
    PersonalizationContext? personalization,
  }) {
    final items = <AppearanceRecommendation>[];
    if (buzzCutSchedule.isOverdue &&
        (personalization == null ||
            personalization.isAppearanceEnabled(AppearanceModule.buzzCut))) {
      items.add(
        AppearanceRecommendation(
          title: 'Appearance',
          message:
              'Refresh the 1-guard buzz cut; it is ${buzzCutSchedule.daysOverdue} days overdue.',
          priority: 0,
        ),
      );
    }
    if (score.beard < 70 &&
        (personalization == null ||
            personalization.isAppearanceEnabled(AppearanceModule.beard))) {
      items.add(
        const AppearanceRecommendation(
          title: 'Appearance',
          message: 'Tighten beard trim, line-up, wash, oil, and brush rhythm.',
          priority: 1,
        ),
      );
    }
    if (score.skinRoutineCompletion < 70 &&
        (personalization == null ||
            personalization.isAppearanceEnabled(AppearanceModule.skin))) {
      items.add(
        const AppearanceRecommendation(
          title: 'Appearance',
          message:
              'Complete face wash, moisturizer, sunscreen, and night care.',
          priority: 2,
        ),
      );
    }
    if (score.scalpRoutineCompletion < 70 &&
        (personalization == null ||
            personalization.isAppearanceEnabled(AppearanceModule.scalp))) {
      items.add(
        const AppearanceRecommendation(
          title: 'Appearance',
          message:
              'Complete scalp wash, moisturize, massage, and sun protection.',
          priority: 2,
        ),
      );
    }
    if (items.isEmpty) {
      items.add(
        const AppearanceRecommendation(
          title: 'Appearance',
          message: 'Appearance routines are aligned today.',
          priority: 3,
        ),
      );
    }
    items.sort((left, right) => left.priority.compareTo(right.priority));
    return List<AppearanceRecommendation>.unmodifiable(items.take(5));
  }

  List<AppearanceWarning> warnings({
    required AppearanceScore score,
    required BuzzCutSchedule buzzCutSchedule,
    PersonalizationContext? personalization,
  }) {
    final items = <AppearanceWarning>[];
    if (buzzCutSchedule.isOverdue &&
        (personalization == null ||
            personalization.isAppearanceEnabled(AppearanceModule.buzzCut))) {
      items.add(
        AppearanceWarning(
          title: 'Buzz cut overdue',
          message: 'The 1-guard buzz cut schedule is past its interval.',
          priority: 0,
        ),
      );
    }
    if (score.photoCompliance < 100) {
      items.add(
        const AppearanceWarning(
          title: 'Progress photo gap',
          message: 'Appearance progress photos are incomplete for this date.',
          priority: 2,
        ),
      );
    }
    if (score.routineCompletion < 50) {
      items.add(
        const AppearanceWarning(
          title: 'Routine gap',
          message: 'Core appearance routine completion is behind today.',
          priority: 2,
        ),
      );
    }
    items.sort((left, right) => left.priority.compareTo(right.priority));
    return List<AppearanceWarning>.unmodifiable(items);
  }
}
