import '../models/knowledge_models.dart';

final List<PhaseDefinition> phaseDefinitions = <PhaseDefinition>[
  PhaseDefinition(
    phaseNumber: 1,
    title: 'Foundation Reset',
    description:
        'Reset identity, environment, hydration, movement, and baseline routines.',
    startDay: 1,
    endDay: 30,
    goals: const <String>[
      'Create daily rhythm',
      'Build basic hydration and movement consistency',
      'Capture starting measurements',
    ],
    priorityHabitIdentifiers: const <String>[
      'morning_water',
      'morning_walk',
      'sleep_target',
      'journal',
    ],
    recommendedFocus: 'Stability before intensity.',
  ),
  PhaseDefinition(
    phaseNumber: 2,
    title: 'Discipline Build',
    description:
        'Increase routine consistency and introduce stronger training structure.',
    startDay: 31,
    endDay: 90,
    goals: const <String>[
      'Strengthen morning and evening routines',
      'Improve workout adherence',
      'Reduce avoidable misses',
    ],
    priorityHabitIdentifiers: const <String>[
      'workout',
      'protein_goal',
      'stretching',
      'meditation',
    ],
    recommendedFocus: 'Repeatable discipline and fewer skipped days.',
  ),
  PhaseDefinition(
    phaseNumber: 3,
    title: 'Strength & Fat Loss',
    description: 'Focus training, nutrition, recovery, and measurement habits.',
    startDay: 91,
    endDay: 180,
    goals: const <String>[
      'Improve strength consistency',
      'Track body changes',
      'Protect recovery while workload increases',
    ],
    priorityHabitIdentifiers: const <String>[
      'workout',
      'protein_goal',
      'weight_check',
      'body_measurement',
    ],
    recommendedFocus: 'Measured effort with recovery guardrails.',
  ),
  PhaseDefinition(
    phaseNumber: 4,
    title: 'Performance Upgrade',
    description:
        'Upgrade conditioning, appearance maintenance, and long-term routines.',
    startDay: 181,
    endDay: 270,
    goals: const <String>[
      'Increase movement capacity',
      'Improve visible consistency',
      'Make routines resilient under pressure',
    ],
    priorityHabitIdentifiers: const <String>[
      'morning_walk',
      'recovery',
      'skin_care',
      'scalp_care',
    ],
    recommendedFocus: 'Higher standard, same simple foundation.',
  ),
  PhaseDefinition(
    phaseNumber: 5,
    title: 'Maintenance & Identity',
    description:
        'Consolidate the 365-day operating system into a durable identity.',
    startDay: 271,
    endDay: 365,
    goals: const <String>[
      'Maintain identity-level standards',
      'Review long-term signals',
      'Prepare the next cycle',
    ],
    priorityHabitIdentifiers: const <String>[
      'journal',
      'progress_photo',
      'recovery',
      'smoking_log',
    ],
    recommendedFocus: 'Sustain the system without novelty.',
  ),
];
