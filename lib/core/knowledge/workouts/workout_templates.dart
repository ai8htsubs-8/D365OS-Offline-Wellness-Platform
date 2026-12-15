import '../models/knowledge_models.dart';

final List<WorkoutTemplate> workoutTemplates = <WorkoutTemplate>[
  WorkoutTemplate(
    identifier: 'strength_foundation',
    title: 'Strength Foundation',
    description: 'Full-body strength session for foundation phases.',
    focusArea: 'Strength',
    exerciseNames: const <String>[
      'Squat pattern',
      'Push pattern',
      'Pull pattern',
      'Hinge pattern',
    ],
    durationMinutes: 45,
    difficultyLevel: 2,
  ),
  WorkoutTemplate(
    identifier: 'cardio_walk',
    title: 'Cardio Walk',
    description: 'Zone-friendly walking session for aerobic consistency.',
    focusArea: 'Cardio',
    exerciseNames: const <String>['Brisk walk', 'Cool down walk'],
    durationMinutes: 35,
    difficultyLevel: 1,
  ),
];
