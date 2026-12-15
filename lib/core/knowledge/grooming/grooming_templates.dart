import '../models/knowledge_models.dart';

final List<GroomingTemplate> groomingTemplates = <GroomingTemplate>[
  GroomingTemplate(
    identifier: 'beard_weekly_check',
    title: 'Beard Weekly Check',
    intervalDays: 7,
    category: KnowledgeCategory.grooming,
    habitIdentifier: 'beard_care',
  ),
  GroomingTemplate(
    identifier: 'buzz_cut_interval',
    title: 'Buzz Cut Interval',
    intervalDays: 14,
    category: KnowledgeCategory.grooming,
    habitIdentifier: 'buzz_cut_maintenance',
  ),
  GroomingTemplate(
    identifier: 'skin_daily_check',
    title: 'Skin Daily Check',
    intervalDays: 1,
    category: KnowledgeCategory.appearance,
    habitIdentifier: 'skin_care',
  ),
];
