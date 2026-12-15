import '../models/knowledge_models.dart';

final List<MissionTemplate> missionTemplates = <MissionTemplate>[
  MissionTemplate(
    identifier: 'consistency_day',
    title: 'Consistency Day',
    description: 'Protect the core daily standards.',
    habitIdentifiers: const <String>[
      'morning_water',
      'morning_walk',
      'journal',
    ],
    focus: 'Consistency',
  ),
  MissionTemplate(
    identifier: 'recovery_day',
    title: 'Recovery Day',
    description: 'Lower load while preserving the identity system.',
    habitIdentifiers: const <String>['recovery', 'sleep_target', 'stretching'],
    focus: 'Recovery',
  ),
  MissionTemplate(
    identifier: 'fitness_day',
    title: 'Fitness Day',
    description: 'Training and nutrition aligned to the current phase.',
    habitIdentifiers: const <String>['workout', 'protein_goal', 'morning_walk'],
    focus: 'Fitness',
  ),
  MissionTemplate(
    identifier: 'appearance_day',
    title: 'Appearance Day',
    description: 'Visible maintenance standards.',
    habitIdentifiers: const <String>['skin_care', 'beard_care', 'scalp_care'],
    focus: 'Appearance',
  ),
  MissionTemplate(
    identifier: 'cardio_day',
    title: 'Cardio Day',
    description: 'Movement capacity without overcomplication.',
    habitIdentifiers: const <String>['morning_walk', 'stretching'],
    focus: 'Cardio',
  ),
  MissionTemplate(
    identifier: 'measurement_day',
    title: 'Measurement Day',
    description: 'Capture objective progress signals.',
    habitIdentifiers: const <String>[
      'weight_check',
      'body_measurement',
      'progress_photo',
    ],
    focus: 'Measurement',
  ),
  MissionTemplate(
    identifier: 'reset_day',
    title: 'Reset Day',
    description: 'Return to the baseline after a miss or drift.',
    habitIdentifiers: const <String>['morning_water', 'journal', 'recovery'],
    focus: 'Reset',
  ),
];
