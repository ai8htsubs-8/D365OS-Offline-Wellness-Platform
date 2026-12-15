import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/dependency_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/enums/database_enums.dart';
import '../../../core/database/models/achievement_model.dart';
import '../../../core/database/models/ritual_task_model.dart';
import '../../../core/database/repositories/achievement_repository.dart';
import '../../../core/database/repositories/app_settings_repository.dart';
import '../../../core/database/repositories/ritual_task_repository.dart';
import '../../../core/database/schema/database_schema.dart';
import '../../../core/discipline/discipline.dart';
import '../../../core/knowledge/models/knowledge_models.dart';
import '../../../core/knowledge/repositories/knowledge_repository.dart';
import '../../../core/planning/planning.dart';
import '../../../core/security/app_setup_repository.dart';
import '../../../core/transformation/transformation.dart';
import '../../../core/database/repositories/security_profile_repository.dart';

typedef ExecutionDashboardClock = DateTime Function();

final executionDashboardClockProvider = Provider<ExecutionDashboardClock>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

final executionAchievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => AchievementRepository(ref.watch(appDatabaseProvider)),
);

final executionDashboardControllerProvider =
    Provider<ExecutionDashboardController>((ref) {
      return ExecutionDashboardController(
        planningService: ref.watch(planningProvider),
        taskRepository: ref.watch(ritualTaskRepositoryProvider),
        settingsRepository: ref.watch(appSettingsRepositoryProvider),
        achievementRepository: ref.watch(
          executionAchievementRepositoryProvider,
        ),
        securityProfileRepository: ref.watch(securityProfileRepositoryProvider),
        setupRepository: ref.watch(appSetupRepositoryProvider),
        knowledgeRepository: ref.watch(knowledgeRepositoryProvider),
        disciplineEngineService: ref.watch(disciplineEngineProvider),
        transformationEngineService: ref.watch(transformationEngineProvider),
      );
    });

final executionDashboardProvider = FutureProvider<ExecutionDashboardState>((
  ref,
) async {
  final controller = ref.watch(executionDashboardControllerProvider);
  final now = ref.watch(executionDashboardClockProvider)();
  return controller.load(now: now);
});

final class ExecutionDashboardController {
  const ExecutionDashboardController({
    required this.planningService,
    required this.taskRepository,
    required this.settingsRepository,
    required this.achievementRepository,
    required this.securityProfileRepository,
    required this.setupRepository,
    required this.knowledgeRepository,
    required this.disciplineEngineService,
    required this.transformationEngineService,
  });

  final PlanningService planningService;
  final RitualTaskRepository taskRepository;
  final AppSettingsRepository settingsRepository;
  final AchievementRepository achievementRepository;
  final SecurityProfileRepository securityProfileRepository;
  final AppSetupRepository setupRepository;
  final KnowledgeRepository knowledgeRepository;
  final DisciplineEngineService disciplineEngineService;
  final TransformationEngineService transformationEngineService;

  Future<ExecutionDashboardState> load({required DateTime now}) async {
    final normalizedNow = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );
    final plan = await planningService.ensureTodayPlan(today: normalizedNow);
    final localDate = localDateFromDateTime(plan.journeyState.today);
    final tasks = await taskRepository.getByDate(localDate);
    final disciplineSnapshot = await disciplineEngineService
        .loadSnapshotForPlan(plan: plan);
    final transformationSnapshot = await transformationEngineService
        .loadTodaySnapshot(today: normalizedNow);
    final achievements = await achievementRepository.list();
    final settings = await _loadSettings();
    final routineCards = _buildRoutineCards(plan, tasks);
    final routineTaskGroups = _groupTasksByRoutine(plan, tasks);
    final summary = ExecutionSummary.fromTasks(tasks);
    final profile = await securityProfileRepository.getActiveProfile();

    return ExecutionDashboardState(
      now: normalizedNow,
      plan: plan,
      tasks: List<RitualTaskModel>.unmodifiable(tasks),
      routineCards: routineCards,
      routineTaskGroups: routineTaskGroups,
      summary: summary,
      progress: ProgressDashboardSummary(
        currentStreak: plan.journeyState.daysCompleted,
        transformationSnapshot: transformationSnapshot,
        disciplineScore: disciplineSnapshot.overallScore,
        movementScore: disciplineSnapshot.movementScore,
        hydrationScore: disciplineSnapshot.hydrationScore,
        sleepScore: disciplineSnapshot.sleepScore,
        smokingScore: disciplineSnapshot.smokingScore,
        missionScore: disciplineSnapshot.missionScore,
        currentPriority: disciplineSnapshot.nextPriority,
        warnings: disciplineSnapshot.warnings,
        recommendations: disciplineSnapshot.recommendations,
        journeyCompletionPercent: plan.journeyState.overallProgress,
        tasksCompletedToday: summary.completed,
        unlockedAchievements: achievements
            .where((item) => item.unlockedAt != null)
            .toList(growable: false),
      ),
      settings: SettingsDashboardSummary(
        journeyStartDate: await setupRepository.getJourneyStartDate(),
        targetSummary: settings.targetSummary,
        securitySummary: profile == null
            ? 'PIN not configured'
            : 'PIN protected',
        biometricSummary: await setupRepository.isBiometricEnabled()
            ? 'Enabled'
            : 'Not enabled',
        autoLockSummary:
            '${await setupRepository.getSessionTimeoutSeconds()} seconds',
        appVersion: AppConstants.appVersion,
        databaseVersion: D365DatabaseSchema.version.toString(),
        knowledgeVersion: '1.0.0',
        planningEngineVersion: '1.0.0',
      ),
    );
  }

  Future<RitualTaskModel> updateTaskStatus({
    required RitualTaskModel task,
    required TaskStatus status,
    required DateTime now,
  }) {
    final updated = _copyTaskWithStatus(
      task: task,
      status: status,
      completedAt: status == TaskStatus.completed
          ? now.toUtc().toIso8601String()
          : null,
    );
    return taskRepository.update(updated);
  }

  List<RoutineDashboardItem> _buildRoutineCards(
    ExecutionPlan plan,
    List<RitualTaskModel> tasks,
  ) {
    final activeById = <String, RoutineInstance>{
      for (final routine in plan.routines) routine.identifier: routine,
    };
    final taskGroups = _groupTasksByRoutine(plan, tasks);
    final countsByRoutine = <String, int>{
      for (final group in taskGroups)
        group.routine.identifier: group.tasks.length,
    };
    return knowledgeRepository
        .load()
        .routines
        .map((definition) {
          final active = activeById[definition.identifier];
          return RoutineDashboardItem(
            identifier: definition.identifier,
            title: definition.title,
            description: definition.description,
            window: definition.recommendedWindow ?? 'today',
            active: active != null,
            taskCount: countsByRoutine[definition.identifier] ?? 0,
          );
        })
        .toList(growable: false);
  }

  List<RoutineTaskGroup> _groupTasksByRoutine(
    ExecutionPlan plan,
    List<RitualTaskModel> tasks,
  ) {
    final habitsByTitle = <String, HabitDefinition>{
      for (final habit in knowledgeRepository.habitsById.values)
        habit.title: habit,
    };
    final remaining = tasks.toList();
    final groups = <RoutineTaskGroup>[];

    for (final routine in plan.routines) {
      final routineDefinition = knowledgeRepository.routineById(
        routine.identifier,
      );
      final habitIds = routineDefinition.habitIdentifiers.toSet();
      final groupTasks = <RitualTaskModel>[];
      for (final task in List<RitualTaskModel>.from(remaining)) {
        final habit = habitsByTitle[task.title];
        if (habit != null && habitIds.contains(habit.identifier)) {
          groupTasks.add(task);
          remaining.remove(task);
        }
      }
      groups.add(RoutineTaskGroup(routine: routine, tasks: groupTasks));
    }

    if (remaining.isNotEmpty) {
      groups.add(
        RoutineTaskGroup(
          routine: RoutineInstance.fromDefinition(
            definition: RoutineDefinition(
              identifier: 'additional_tasks',
              title: 'Additional Tasks',
              description: 'Mission and phase tasks outside a routine.',
              habitIdentifiers: const <String>[],
              recommendedWindow: 'today',
            ),
            generatedDate: plan.journeyState.today,
          ),
          tasks: List<RitualTaskModel>.unmodifiable(remaining),
        ),
      );
    }
    return List<RoutineTaskGroup>.unmodifiable(groups);
  }

  Future<_SettingsTargets> _loadSettings() async {
    final values = <String, String?>{
      'water_target_ml': await settingsRepository.getValue('water_target_ml'),
      'steps_target': await settingsRepository.getValue('steps_target'),
      'sleep_target_minutes': await settingsRepository.getValue(
        'sleep_target_minutes',
      ),
      'workout_days_per_week': await settingsRepository.getValue(
        'workout_days_per_week',
      ),
    };
    return _SettingsTargets(values);
  }

  RitualTaskModel _copyTaskWithStatus({
    required RitualTaskModel task,
    required TaskStatus status,
    required String? completedAt,
  }) {
    return RitualTaskModel(
      id: task.id,
      dailyPlanId: task.dailyPlanId,
      taskDate: task.taskDate,
      category: task.category,
      title: task.title,
      description: task.description,
      targetValue: task.targetValue,
      targetUnit: task.targetUnit,
      actualValue: task.actualValue,
      actualUnit: task.actualUnit,
      status: status,
      priority: task.priority,
      scheduledTime: task.scheduledTime,
      completedAt: completedAt,
      notes: task.notes,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      deletedAt: task.deletedAt,
    );
  }
}

final class ExecutionDashboardState {
  const ExecutionDashboardState({
    required this.now,
    required this.plan,
    required this.tasks,
    required this.routineCards,
    required this.routineTaskGroups,
    required this.summary,
    required this.progress,
    required this.settings,
  });

  final DateTime now;
  final ExecutionPlan plan;
  final List<RitualTaskModel> tasks;
  final List<RoutineDashboardItem> routineCards;
  final List<RoutineTaskGroup> routineTaskGroups;
  final ExecutionSummary summary;
  final ProgressDashboardSummary progress;
  final SettingsDashboardSummary settings;
}

final class ExecutionSummary {
  const ExecutionSummary({
    required this.total,
    required this.completed,
    required this.pending,
    required this.skipped,
    required this.postponed,
  });

  factory ExecutionSummary.fromTasks(List<RitualTaskModel> tasks) {
    int count(TaskStatus status) =>
        tasks.where((task) => task.status == status).length;
    return ExecutionSummary(
      total: tasks.length,
      completed: count(TaskStatus.completed),
      pending: count(TaskStatus.pending),
      skipped: count(TaskStatus.skipped),
      postponed: count(TaskStatus.postponed),
    );
  }

  final int total;
  final int completed;
  final int pending;
  final int skipped;
  final int postponed;

  double get completedPercent => total == 0 ? 0 : completed / total;
  double get pendingPercent => total == 0 ? 0 : pending / total;
  double get skippedPercent => total == 0 ? 0 : skipped / total;
  double get postponedPercent => total == 0 ? 0 : postponed / total;
}

final class RoutineDashboardItem {
  const RoutineDashboardItem({
    required this.identifier,
    required this.title,
    required this.description,
    required this.window,
    required this.active,
    required this.taskCount,
  });

  final String identifier;
  final String title;
  final String description;
  final String window;
  final bool active;
  final int taskCount;
}

final class RoutineTaskGroup {
  const RoutineTaskGroup({required this.routine, required this.tasks});

  final RoutineInstance routine;
  final List<RitualTaskModel> tasks;
}

final class ProgressDashboardSummary {
  const ProgressDashboardSummary({
    required this.currentStreak,
    required this.transformationSnapshot,
    required this.disciplineScore,
    required this.movementScore,
    required this.hydrationScore,
    required this.sleepScore,
    required this.smokingScore,
    required this.missionScore,
    required this.currentPriority,
    required this.warnings,
    required this.recommendations,
    required this.journeyCompletionPercent,
    required this.tasksCompletedToday,
    required this.unlockedAchievements,
  });

  final int currentStreak;
  final TransformationSnapshot? transformationSnapshot;
  final double? disciplineScore;
  final double movementScore;
  final double hydrationScore;
  final double sleepScore;
  final double smokingScore;
  final double missionScore;
  final String currentPriority;
  final List<String> warnings;
  final List<String> recommendations;
  final double journeyCompletionPercent;
  final int tasksCompletedToday;
  final List<AchievementModel> unlockedAchievements;
}

final class SettingsDashboardSummary {
  const SettingsDashboardSummary({
    required this.journeyStartDate,
    required this.targetSummary,
    required this.securitySummary,
    required this.biometricSummary,
    required this.autoLockSummary,
    required this.appVersion,
    required this.databaseVersion,
    required this.knowledgeVersion,
    required this.planningEngineVersion,
  });

  final String? journeyStartDate;
  final String targetSummary;
  final String securitySummary;
  final String biometricSummary;
  final String autoLockSummary;
  final String appVersion;
  final String databaseVersion;
  final String knowledgeVersion;
  final String planningEngineVersion;
}

final class _SettingsTargets {
  const _SettingsTargets(this.values);

  final Map<String, String?> values;

  String get targetSummary {
    final water = values['water_target_ml'] ?? '3000';
    final steps = values['steps_target'] ?? '8000';
    final sleep = values['sleep_target_minutes'] ?? '420';
    final workouts = values['workout_days_per_week'] ?? '5';
    return '$water ml water, $steps steps, $sleep min sleep, $workouts workouts/week';
  }
}
