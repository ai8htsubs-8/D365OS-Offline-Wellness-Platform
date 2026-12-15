import '../models/knowledge_models.dart';

final List<SmokingTemplate> smokingTemplates = <SmokingTemplate>[
  SmokingTemplate(
    identifier: 'smoking_awareness_log',
    title: 'Smoking Awareness Log',
    targetMaxCigarettes: 0,
    trackingPrompt: 'Log count, trigger, and context.',
    reductionStep: 1,
  ),
];
