import '../models/exercise_models.dart';
import 'exercise_library.dart';

final class WorkoutPlanTemplates {
  const WorkoutPlanTemplates._();

  static List<WorkoutPlan> get all => <WorkoutPlan>[
    beginner,
    fatLoss,
    muscleGain,
    maintenance,
    recovery,
    officeDay,
    travelDay,
  ];

  static WorkoutPlan get beginner => WorkoutPlan(
    identifier: 'beginner',
    title: 'Beginner',
    description: 'Balanced low-friction session for early consistency.',
    goal: 'Build the exercise habit without recovery debt.',
    estimatedDurationMinutes: 35,
    difficultyLevel: 1,
    recoveryStatus: RecoveryStatus.ready,
    exerciseGroups: <ExerciseGroup>[
      ExerciseGroup(
        title: 'Warm-up',
        primaryBodyPart: BodyPart.cardio,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('walking'),
            sets: 1,
            durationSeconds: 600,
            restSeconds: 0,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('mobility'),
            sets: 1,
            durationSeconds: 300,
            restSeconds: 0,
          ),
        ],
      ),
      ExerciseGroup(
        title: 'Foundation Strength',
        primaryBodyPart: BodyPart.legs,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('squats'),
            sets: 3,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('pushups'),
            sets: 3,
            reps: 8,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('rows'),
            sets: 3,
            reps: 10,
          ),
        ],
      ),
      ExerciseGroup(
        title: 'Core',
        primaryBodyPart: BodyPart.core,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('plank'),
            sets: 3,
            durationSeconds: 30,
          ),
        ],
      ),
    ],
  );

  static WorkoutPlan get fatLoss => WorkoutPlan(
    identifier: 'fat_loss',
    title: 'Fat Loss',
    description: 'Higher movement density with full-body strength.',
    goal: 'Increase calorie expenditure while preserving muscle.',
    estimatedDurationMinutes: 45,
    difficultyLevel: 2,
    recoveryStatus: RecoveryStatus.ready,
    exerciseGroups: <ExerciseGroup>[
      ExerciseGroup(
        title: 'Cardio Base',
        primaryBodyPart: BodyPart.cardio,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('jogging'),
            sets: 1,
            durationSeconds: 900,
            restSeconds: 0,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('mountain_climber'),
            sets: 3,
            durationSeconds: 45,
          ),
        ],
      ),
      ExerciseGroup(
        title: 'Metabolic Strength',
        primaryBodyPart: BodyPart.legs,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('squats'),
            sets: 4,
            reps: 12,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('lunges'),
            sets: 3,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('burpees'),
            sets: 3,
            reps: 8,
          ),
        ],
      ),
    ],
  );

  static WorkoutPlan get muscleGain => WorkoutPlan(
    identifier: 'muscle_gain',
    title: 'Muscle Gain',
    description: 'Structured hypertrophy session across major muscle groups.',
    goal: 'Progressively load strength patterns.',
    estimatedDurationMinutes: 55,
    difficultyLevel: 3,
    recoveryStatus: RecoveryStatus.ready,
    exerciseGroups: <ExerciseGroup>[
      ExerciseGroup(
        title: 'Push',
        primaryBodyPart: BodyPart.chest,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('bench_press'),
            sets: 4,
            reps: 8,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('incline_press'),
            sets: 3,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('shoulder_press'),
            sets: 3,
            reps: 10,
          ),
        ],
      ),
      ExerciseGroup(
        title: 'Pull and Legs',
        primaryBodyPart: BodyPart.back,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('rows'),
            sets: 4,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('leg_press'),
            sets: 4,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('bicep_curl'),
            sets: 3,
            reps: 12,
          ),
        ],
      ),
    ],
  );

  static WorkoutPlan get maintenance => WorkoutPlan(
    identifier: 'maintenance',
    title: 'Maintenance',
    description: 'Moderate total-body session for steady progress.',
    goal: 'Preserve strength, movement, and recovery balance.',
    estimatedDurationMinutes: 40,
    difficultyLevel: 2,
    recoveryStatus: RecoveryStatus.ready,
    exerciseGroups: <ExerciseGroup>[
      ExerciseGroup(
        title: 'Total Body',
        primaryBodyPart: BodyPart.legs,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('cycling'),
            sets: 1,
            durationSeconds: 900,
            restSeconds: 0,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('glute_bridge'),
            sets: 3,
            reps: 12,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('lat_pulldown'),
            sets: 3,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('face_pull'),
            sets: 3,
            reps: 15,
          ),
        ],
      ),
    ],
  );

  static WorkoutPlan get recovery => WorkoutPlan(
    identifier: 'recovery',
    title: 'Recovery',
    description: 'Low-load session for sore or low-energy days.',
    goal: 'Move enough to recover without chasing intensity.',
    estimatedDurationMinutes: 25,
    difficultyLevel: 1,
    recoveryStatus: RecoveryStatus.light,
    exerciseGroups: <ExerciseGroup>[
      ExerciseGroup(
        title: 'Restore',
        primaryBodyPart: BodyPart.recovery,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('walking'),
            sets: 1,
            durationSeconds: 900,
            restSeconds: 0,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('stretching'),
            sets: 1,
            durationSeconds: 600,
            restSeconds: 0,
          ),
        ],
      ),
    ],
  );

  static WorkoutPlan get officeDay => WorkoutPlan(
    identifier: 'office_day',
    title: 'Office Day',
    description: 'Short, quiet movement for work-heavy days.',
    goal: 'Break sedentary time and keep routine intact.',
    estimatedDurationMinutes: 20,
    difficultyLevel: 1,
    recoveryStatus: RecoveryStatus.light,
    exerciseGroups: <ExerciseGroup>[
      ExerciseGroup(
        title: 'Desk Reset',
        primaryBodyPart: BodyPart.mobility,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('walking'),
            sets: 1,
            durationSeconds: 600,
            restSeconds: 0,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('dead_bug'),
            sets: 2,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('mobility'),
            sets: 1,
            durationSeconds: 300,
            restSeconds: 0,
          ),
        ],
      ),
    ],
  );

  static WorkoutPlan get travelDay => WorkoutPlan(
    identifier: 'travel_day',
    title: 'Travel Day',
    description: 'No-equipment session that survives schedule disruption.',
    goal: 'Keep the streak with portable movements.',
    estimatedDurationMinutes: 25,
    difficultyLevel: 1,
    recoveryStatus: RecoveryStatus.light,
    exerciseGroups: <ExerciseGroup>[
      ExerciseGroup(
        title: 'Portable Strength',
        primaryBodyPart: BodyPart.legs,
        sets: <ExerciseSet>[
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('walking'),
            sets: 1,
            durationSeconds: 600,
            restSeconds: 0,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('lunges'),
            sets: 2,
            reps: 10,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('pushups'),
            sets: 2,
            reps: 8,
          ),
          ExerciseSet(
            exercise: ExerciseLibrary.byIdentifier('plank'),
            sets: 2,
            durationSeconds: 30,
          ),
        ],
      ),
    ],
  );

  static WorkoutPlan byIdentifier(String identifier) {
    return all.firstWhere(
      (plan) => plan.identifier == identifier,
      orElse: () => throw ArgumentError('Unknown workout plan: $identifier'),
    );
  }
}
