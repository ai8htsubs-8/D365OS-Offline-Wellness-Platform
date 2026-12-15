import '../models/knowledge_models.dart';

final List<RoutineDefinition> routineDefinitions = <RoutineDefinition>[
  RoutineDefinition(
    identifier: 'morning_routine',
    title: 'Morning Routine',
    description: 'Wake-up sequence for hydration, movement, and intent.',
    habitIdentifiers: const <String>[
      'morning_water',
      'morning_walk',
      'journal',
    ],
    recommendedWindow: 'morning',
  ),
  RoutineDefinition(
    identifier: 'office_routine',
    title: 'Office Routine',
    description:
        'Workday support routine for nutrition, hydration, and smoking awareness.',
    habitIdentifiers: const <String>[
      'protein_goal',
      'smoking_log',
      'stretching',
    ],
    recommendedWindow: 'workday',
  ),
  RoutineDefinition(
    identifier: 'evening_routine',
    title: 'Evening Routine',
    description: 'Shutdown sequence for recovery, appearance, and sleep.',
    habitIdentifiers: const <String>[
      'skin_care',
      'scalp_care',
      'sleep_target',
      'meditation',
    ],
    recommendedWindow: 'evening',
  ),
  RoutineDefinition(
    identifier: 'weekend_routine',
    title: 'Weekend Routine',
    description: 'Maintenance sequence for measurements and visible standards.',
    habitIdentifiers: const <String>[
      'weight_check',
      'body_measurement',
      'progress_photo',
      'beard_care',
      'buzz_cut_maintenance',
    ],
    recommendedWindow: 'weekend',
  ),
  RoutineDefinition(
    identifier: 'recovery_routine',
    title: 'Recovery Routine',
    description: 'Lower-intensity routine for low sleep or high fatigue days.',
    habitIdentifiers: const <String>[
      'recovery',
      'stretching',
      'meditation',
      'sleep_target',
    ],
    recommendedWindow: 'as_needed',
  ),
];
