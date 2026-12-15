import '../models/knowledge_models.dart';

final List<HydrationTemplate> hydrationTemplates = <HydrationTemplate>[
  HydrationTemplate(
    identifier: 'daily_hydration_baseline',
    title: 'Daily Hydration Baseline',
    targetMl: 3000,
    minimumMl: 2000,
    frequency: KnowledgeFrequency.daily,
  ),
];
