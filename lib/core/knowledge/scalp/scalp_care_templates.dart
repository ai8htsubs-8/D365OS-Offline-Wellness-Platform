import '../models/knowledge_models.dart';

final List<ScalpCareTemplate> scalpCareTemplates = <ScalpCareTemplate>[
  ScalpCareTemplate(
    identifier: 'daily_scalp_care',
    title: 'Daily Scalp Care',
    frequency: KnowledgeFrequency.daily,
    steps: const <String>[
      'Cleanse as configured',
      'Apply configured care product',
      'Record irritation if present',
    ],
    habitIdentifier: 'scalp_care',
  ),
];
