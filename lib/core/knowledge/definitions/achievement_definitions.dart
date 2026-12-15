import '../models/knowledge_models.dart';

final List<AchievementDefinition> achievementDefinitions =
    <AchievementDefinition>[
      AchievementDefinition(
        identifier: 'first_day_completed',
        title: 'First Day Completed',
        description: 'Complete the first day of the 365-day journey.',
        triggerKey: 'day_completed',
        targetValue: 1,
      ),
      AchievementDefinition(
        identifier: 'seven_day_streak',
        title: 'Seven Day Streak',
        description: 'Complete seven consecutive days.',
        triggerKey: 'streak_days',
        targetValue: 7,
      ),
      AchievementDefinition(
        identifier: 'thirty_day_streak',
        title: 'Thirty Day Streak',
        description: 'Complete thirty consecutive days.',
        triggerKey: 'streak_days',
        targetValue: 30,
      ),
    ];
