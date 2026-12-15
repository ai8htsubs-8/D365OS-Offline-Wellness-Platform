import '../models/knowledge_models.dart';

final List<RecommendationTemplate> recommendationTemplates =
    <RecommendationTemplate>[
      RecommendationTemplate(
        identifier: 'hydration_reminder',
        title: 'Hydration reminder',
        message: 'Close the hydration gap before adding more intensity.',
        category: KnowledgeCategory.hydration,
        priority: KnowledgePriority.normal,
      ),
      RecommendationTemplate(
        identifier: 'recovery_advice',
        title: 'Recovery advice',
        message:
            'Reduce load and protect recovery without dropping the routine.',
        category: KnowledgeCategory.recovery,
        priority: KnowledgePriority.high,
      ),
      RecommendationTemplate(
        identifier: 'workout_reminder',
        title: 'Workout reminder',
        message: 'Complete the planned workout or a minimum viable substitute.',
        category: KnowledgeCategory.workout,
        priority: KnowledgePriority.high,
      ),
      RecommendationTemplate(
        identifier: 'sleep_advice',
        title: 'Sleep advice',
        message: 'Protect tonight by starting the wind-down earlier.',
        category: KnowledgeCategory.sleep,
        priority: KnowledgePriority.high,
      ),
      RecommendationTemplate(
        identifier: 'smoking_reduction_encouragement',
        title: 'Smoking reduction encouragement',
        message: 'Log the trigger and aim for one fewer avoidable cigarette.',
        category: KnowledgeCategory.smoking,
        priority: KnowledgePriority.normal,
      ),
      RecommendationTemplate(
        identifier: 'appearance_reminder',
        title: 'Appearance reminder',
        message: 'Check grooming standards before the week starts.',
        category: KnowledgeCategory.appearance,
        priority: KnowledgePriority.normal,
      ),
    ];
