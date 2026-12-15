import '../../database/enums/database_enums.dart';
import '../../database/models/model_helpers.dart';
import '../../database/models/ritual_task_model.dart';
import '../../database/repositories/ritual_task_repository.dart';
import '../../health_engine/health_engine.dart';
import '../../planning/planning.dart';
import '../calculators/workout_calculator.dart';
import '../models/exercise_models.dart';
import '../repositories/workout_session_repository.dart';
import '../templates/workout_plan_templates.dart';
import '../validation/workout_validator.dart';
import '../../profile/models/profile_models.dart';
import '../../profile/repositories/user_profile_repository.dart';
import '../../profile/personalization/personalization_engine_service.dart';

final class WorkoutEngineService {
  const WorkoutEngineService({
    required this.planningService,
    required this.healthEngineService,
    required this.taskRepository,
    required this.workoutRepository,
    this.calculator = const WorkoutCalculator(),
    this.validator = const WorkoutValidator(),
    this.profileRepository,
    this.personalization = const PersonalizationEngineService(),
  });

  final PlanningService planningService;
  final HealthEngineService healthEngineService;
  final RitualTaskRepository taskRepository;
  final WorkoutSessionRepository workoutRepository;
  final WorkoutCalculator calculator;
  final WorkoutValidator validator;
  final UserProfileRepository? profileRepository;
  final PersonalizationEngineService personalization;

  Future<WorkoutPlan> generateTodaysWorkout({DateTime? today}) async {
    final now = today ?? DateTime.now().toUtc();
    final profile = await profileRepository?.getActive();
    if (profile != null &&
        !profile.healthModules.contains(HealthModule.workouts)) {
      throw StateError('Workouts are disabled for this profile.');
    }
    final executionPlan = await planningService.ensureTodayPlan(today: now);
    final workoutPlan = _personalizePlan(_selectPlan(executionPlan), profile);
    validator.plan(workoutPlan);
    final saved = await workoutRepository.savePlan(workoutPlan);
    await _ensureWorkoutTask(localDate: executionPlan.planDate, plan: saved);
    return saved;
  }

  Future<WorkoutSession> createSession({
    required WorkoutPlan plan,
    required String scheduledDate,
  }) async {
    validator.plan(plan);
    final savedPlan = await workoutRepository.savePlan(plan);
    final session = WorkoutSession(
      plan: savedPlan,
      scheduledDate: scheduledDate,
      status: WorkoutSessionStatus.planned,
      records: _recordsFromPlan(savedPlan),
      summary: calculator.preview(savedPlan),
      createdAt: utcNowIso(),
      updatedAt: utcNowIso(),
    );
    return workoutRepository.createSession(session);
  }

  Future<WorkoutSession> startSession({
    required int sessionId,
    required DateTime startedAt,
  }) async {
    final session = await _session(sessionId);
    validator.canStart(session);
    return workoutRepository.updateSession(
      session.copyWith(
        status: WorkoutSessionStatus.active,
        startedAt: startedAt.toUtc().toIso8601String(),
        updatedAt: utcNowIso(),
      ),
    );
  }

  Future<WorkoutSession> finishSession({
    required int sessionId,
    required DateTime finishedAt,
  }) async {
    final session = await _session(sessionId);
    validator.canFinish(session);
    final startedAt = session.startedAt == null
        ? finishedAt.subtract(
            Duration(minutes: session.summary.durationMinutes),
          )
        : DateTime.parse(session.startedAt!);
    final durationMinutes = finishedAt
        .toUtc()
        .difference(startedAt.toUtc())
        .inMinutes
        .clamp(1, 1440);
    final completedRecords = session.records
        .map(
          (record) => record.copyWith(completed: true, updatedAt: utcNowIso()),
        )
        .toList(growable: false);
    final summary = calculator.complete(
      plan: session.plan,
      durationMinutes: durationMinutes,
      completedExercises: completedRecords.length,
    );
    final completed = await workoutRepository.updateSession(
      session.copyWith(
        status: WorkoutSessionStatus.completed,
        records: completedRecords,
        summary: summary,
        finishedAt: finishedAt.toUtc().toIso8601String(),
        updatedAt: utcNowIso(),
      ),
    );
    await _completePlanningTasks(session: completed);
    await healthEngineService.saveManualStepEntry(
      localDate: completed.scheduledDate,
      steps: summary.estimatedSteps,
      distanceKm: summary.estimatedDistanceKm,
      caloriesBurned: summary.estimatedCalories,
    );
    return completed;
  }

  Future<WorkoutSession> _session(int sessionId) async {
    final session = await workoutRepository.getSession(sessionId);
    if (session == null) {
      throw ArgumentError('Workout session not found');
    }
    return session;
  }

  WorkoutPlan _selectPlan(ExecutionPlan plan) {
    final phaseTitle = plan.phase.title.toLowerCase();
    if (phaseTitle.contains('fat loss')) {
      return WorkoutPlanTemplates.fatLoss;
    }
    if (phaseTitle.contains('strength')) {
      return WorkoutPlanTemplates.muscleGain;
    }
    if (plan.warnings.any(
      (warning) => warning.toLowerCase().contains('sleep'),
    )) {
      return WorkoutPlanTemplates.recovery;
    }
    return WorkoutPlanTemplates.beginner;
  }

  WorkoutPlan _personalizePlan(WorkoutPlan plan, UserProfile? profile) {
    if (profile == null) return plan;
    final seen = <String>{};
    final groups = plan.exerciseGroups
        .map((group) {
          final sets = group.sets
              .where((set) {
                if (!personalization.allowsExercise(profile, set.exercise)) {
                  return false;
                }
                return seen.add(set.exercise.identifier);
              })
              .toList(growable: false);
          return ExerciseGroup(
            title: group.title,
            primaryBodyPart: group.primaryBodyPart,
            sets: sets,
          );
        })
        .where((group) => group.sets.isNotEmpty)
        .toList(growable: false);
    if (groups.isNotEmpty) {
      return WorkoutPlan(
        identifier: plan.identifier,
        title: plan.title,
        description: plan.description,
        goal: plan.goal,
        exerciseGroups: groups,
        estimatedDurationMinutes: plan.estimatedDurationMinutes,
        difficultyLevel: plan.difficultyLevel,
        recoveryStatus: plan.recoveryStatus,
      );
    }
    final fallback = WorkoutPlanTemplates.travelDay;
    return _personalizePlan(fallback, profile);
  }

  List<ExerciseRecord> _recordsFromPlan(WorkoutPlan plan) {
    final records = <ExerciseRecord>[];
    var index = 0;
    for (final group in plan.exerciseGroups) {
      for (final set in group.sets) {
        index++;
        records.add(
          ExerciseRecord(
            exercise: set.exercise,
            groupTitle: group.title,
            setIndex: index,
            plannedSets: set.sets,
            plannedReps: set.reps,
            durationSeconds: set.durationSeconds,
            distanceKm: set.distanceKm,
            weightKg: set.weightKg,
            completed: false,
          ),
        );
      }
    }
    return List<ExerciseRecord>.unmodifiable(records);
  }

  Future<void> _ensureWorkoutTask({
    required String localDate,
    required WorkoutPlan plan,
  }) async {
    final tasks = await taskRepository.getByDate(localDate);
    final title = 'Workout: ${plan.title}';
    final exists = tasks.any((task) => task.title == title);
    if (exists) {
      return;
    }
    await taskRepository.create(
      RitualTaskModel.create(
        taskDate: localDate,
        category: TaskCategory.fitness,
        title: title,
        description: plan.description,
        targetValue: 1,
        targetUnit: 'session',
        priority: TaskPriority.high,
        notes: 'exercise:${plan.identifier}',
      ),
    );
  }

  Future<void> _completePlanningTasks({required WorkoutSession session}) async {
    final tasks = await taskRepository.getByDate(session.scheduledDate);
    final completedAt = session.finishedAt ?? utcNowIso();
    for (final task in tasks) {
      final title = task.title.toLowerCase();
      final isFitness =
          task.category == TaskCategory.fitness ||
          title.contains('workout') ||
          title.contains(session.plan.title.toLowerCase());
      final isMovement =
          task.category == TaskCategory.movement || title.contains('movement');
      if (!isFitness && !isMovement) {
        continue;
      }
      await taskRepository.update(
        task.copyWith(
          status: TaskStatus.completed,
          completedAt: completedAt,
          actualValue: isMovement
              ? session.summary.estimatedSteps.toDouble()
              : 1,
          actualUnit: isMovement ? 'steps' : 'session',
          updatedAt: utcNowIso(),
        ),
      );
    }
  }
}
