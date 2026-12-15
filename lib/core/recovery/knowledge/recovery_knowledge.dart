import '../models/recovery_models.dart';

final class RecoveryKnowledgeBase {
  const RecoveryKnowledgeBase._();

  static const List<RecoveryTarget> targets = <RecoveryTarget>[
    RecoveryTarget(
      type: RecoveryFactorType.sleep,
      label: 'Sleep completion',
      target: 100,
      unit: 'percent',
      weight: 0.18,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.hydration,
      label: 'Hydration completion',
      target: 100,
      unit: 'percent',
      weight: 0.16,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.workoutCompletion,
      label: 'Workout completion',
      target: 100,
      unit: 'percent',
      weight: 0.12,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.workoutIntensity,
      label: 'Workout intensity fit',
      target: 100,
      unit: 'score',
      weight: 0.10,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.nutrition,
      label: 'Nutrition completion',
      target: 100,
      unit: 'score',
      weight: 0.12,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.smoking,
      label: 'Smoking recovery',
      target: 100,
      unit: 'score',
      weight: 0.10,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.currentStreak,
      label: 'Current streak',
      target: 7,
      unit: 'days',
      weight: 0.06,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.discipline,
      label: 'Discipline execution',
      target: 100,
      unit: 'percent',
      weight: 0.10,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.recoveryRoutine,
      label: 'Recovery routines',
      target: 100,
      unit: 'percent',
      weight: 0.04,
    ),
    RecoveryTarget(
      type: RecoveryFactorType.appearance,
      label: 'Appearance recovery',
      target: 100,
      unit: 'score',
      weight: 0.02,
    ),
  ];

  static RecoveryTarget targetFor(RecoveryFactorType type) {
    return targets.firstWhere((item) => item.type == type);
  }

  static const List<String> recoveryRoutineNeedles = <String>[
    'recovery',
    'mobility',
    'stretch',
    'sleep',
    'water',
    'hydration',
    'scalp',
    'skin',
  ];
}
