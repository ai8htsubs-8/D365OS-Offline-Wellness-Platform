import '../../appearance/appearance.dart';
import '../../discipline/discipline.dart';
import '../../exercise/exercise.dart';
import '../../health_engine/health_engine.dart';
import '../../nutrition/nutrition.dart';
import '../../planning/planning.dart';
import '../../recovery/recovery.dart';
import '../calculators/transformation_score_calculator.dart';
import '../models/transformation_models.dart';
import '../repositories/transformation_snapshot_repository.dart';

final class TransformationEngineService {
  const TransformationEngineService({
    required this.planningService,
    required this.disciplineEngineService,
    required this.healthEngineService,
    required this.nutritionEngineService,
    required this.workoutRepository,
    required this.snapshotRepository,
    this.appearanceEngineService,
    this.recoveryEngineService,
    this.calculator = const TransformationScoreCalculator(),
  });

  final PlanningService planningService;
  final DisciplineEngineService disciplineEngineService;
  final HealthEngineService healthEngineService;
  final NutritionEngineService nutritionEngineService;
  final WorkoutSessionRepository workoutRepository;
  final TransformationSnapshotRepository snapshotRepository;
  final AppearanceEngineService? appearanceEngineService;
  final RecoveryEngineService? recoveryEngineService;
  final TransformationScoreCalculator calculator;

  Future<TransformationSnapshot> loadTodaySnapshot({DateTime? today}) {
    return generateTodaySnapshot(today: today ?? DateTime.now().toUtc());
  }

  Future<TransformationSnapshot> generateTodaySnapshot({
    DateTime? today,
    String? localDate,
  }) async {
    final date = localDate == null
        ? today ?? DateTime.now().toUtc()
        : _parseLocalDate(localDate);
    final plan = await planningService.ensureTodayPlan(today: date);
    final snapshotDate = localDate ?? plan.planDate;
    final health = await healthEngineService.loadSummary(
      localDate: snapshotDate,
    );
    final nutrition = await nutritionEngineService.loadSummary(
      localDate: snapshotDate,
    );
    final workouts = await workoutRepository.getSessionsByDate(snapshotDate);
    final recovery = await recoveryEngineService?.generateTodaySnapshot(
      localDate: snapshotDate,
    );
    final discipline = await disciplineEngineService.loadSnapshotForPlan(
      plan: plan,
    );
    final appearance = await appearanceEngineService?.generateSnapshot(
      localDate: snapshotDate,
    );
    final neutralMomentum = await calculateMomentum(
      localDate: snapshotDate,
      currentScore: 50,
    );
    final preliminary = calculator.calculateScore(
      disciplineSnapshot: discipline,
      healthSummary: health,
      nutritionSummary: nutrition,
      workoutSessions: workouts,
      momentum: neutralMomentum,
      recoveryScoreOverride: recovery?.score.overall,
      appearanceScoreOverride: appearance?.score.overall,
    );
    final momentum = await calculateMomentum(
      localDate: snapshotDate,
      currentScore: preliminary.overall,
    );
    final score = calculator.calculateScore(
      disciplineSnapshot: discipline,
      healthSummary: health,
      nutritionSummary: nutrition,
      workoutSessions: workouts,
      momentum: momentum,
      recoveryScoreOverride: recovery?.score.overall,
      appearanceScoreOverride: appearance?.score.overall,
    );
    final readiness = calculateReadiness(
      disciplineSnapshot: discipline,
      healthSummary: health,
      nutritionSummary: nutrition,
      workoutSessions: workouts,
      recoveryScoreOverride: recovery?.score.overall,
    );
    final warnings = _warnings(
      disciplineSnapshot: discipline,
      healthSummary: health,
      nutritionSummary: nutrition,
      appearanceSnapshot: appearance,
      recoverySnapshot: recovery,
    );
    final risk = calculator.risk(
      overallScore: score.overall,
      readiness: readiness,
      warnings: warnings,
    );
    final snapshot = TransformationSnapshot(
      date: snapshotDate,
      overallTransformationScore: score.overall,
      disciplineScore: score.discipline,
      healthScore: score.health,
      exerciseScore: score.exercise,
      nutritionScore: score.nutrition,
      recoveryScore: score.recovery,
      appearanceScore: score.appearance,
      adherenceScore: score.adherence,
      momentumScore: momentum.score,
      readinessScore: readiness.score,
      riskLevel: risk,
      nextBestAction: calculateNextBestAction(
        disciplineSnapshot: discipline,
        healthSummary: health,
        nutritionSummary: nutrition,
        workoutSessions: workouts,
      ),
      warnings: warnings,
      recommendations: _recommendations(
        plan: plan,
        disciplineSnapshot: discipline,
        healthSummary: health,
        nutritionSummary: nutrition,
        readiness: readiness,
        appearanceSnapshot: appearance,
        recoverySnapshot: recovery,
      ),
    );
    return persistSnapshot(snapshot);
  }

  Future<TransformationSnapshot> refreshSnapshotAfterHealthChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<TransformationSnapshot> refreshSnapshotAfterWorkoutChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<TransformationSnapshot> refreshSnapshotAfterNutritionChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<TransformationSnapshot> refreshSnapshotAfterAppearanceChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<TransformationSnapshot> refreshSnapshotAfterRecoveryChange({
    required String localDate,
  }) {
    return generateTodaySnapshot(localDate: localDate);
  }

  Future<TransformationMomentum> calculateMomentum({
    required String localDate,
    required double currentScore,
  }) async {
    final today = _parseLocalDate(localDate);
    final start = _localDate(today.subtract(const Duration(days: 6)));
    final end = _localDate(today.subtract(const Duration(days: 1)));
    final previous = await snapshotRepository.getRange(start, end);
    final recent = previous.length <= 6
        ? previous
        : previous.sublist(previous.length - 6);
    return calculator.momentum(
      currentScore: currentScore,
      previousScores: recent
          .map((snapshot) => snapshot.overallTransformationScore)
          .toList(growable: false),
    );
  }

  TransformationReadiness calculateReadiness({
    required DisciplineSnapshot disciplineSnapshot,
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    required List<WorkoutSession> workoutSessions,
    double? recoveryScoreOverride,
  }) {
    return calculator.readiness(
      disciplineSnapshot: disciplineSnapshot,
      healthSummary: healthSummary,
      nutritionSummary: nutritionSummary,
      workoutSessions: workoutSessions,
      recoveryScoreOverride: recoveryScoreOverride,
    );
  }

  TransformationNextAction calculateNextBestAction({
    required DisciplineSnapshot disciplineSnapshot,
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    required List<WorkoutSession> workoutSessions,
  }) {
    return calculator.nextAction(
      disciplineSnapshot: disciplineSnapshot,
      healthSummary: healthSummary,
      nutritionSummary: nutritionSummary,
      workoutSessions: workoutSessions,
    );
  }

  Future<TransformationSnapshot> persistSnapshot(
    TransformationSnapshot snapshot,
  ) {
    return snapshotRepository.save(snapshot);
  }

  List<TransformationSignal> _warnings({
    required DisciplineSnapshot disciplineSnapshot,
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    AppearanceSnapshot? appearanceSnapshot,
    RecoverySnapshot? recoverySnapshot,
  }) {
    final signals = <TransformationSignal>[];
    signals.addAll(
      disciplineSnapshot.warnings.map(
        (message) => TransformationSignal(
          title: 'Discipline warning',
          message: message,
          source: 'discipline',
          priority: 1,
        ),
      ),
    );
    signals.addAll(
      healthSummary.warnings.map(
        (message) => TransformationSignal(
          title: 'Health warning',
          message: message,
          source: 'health',
          priority: 1,
        ),
      ),
    );
    signals.addAll(
      nutritionSummary.warnings.map(
        (warning) => TransformationSignal(
          title: warning.title,
          message: warning.message,
          source: 'nutrition',
          priority: 2,
        ),
      ),
    );
    if (recoverySnapshot != null) {
      signals.addAll(
        recoverySnapshot.warnings.map(
          (warning) => TransformationSignal(
            title: warning.title,
            message: warning.message,
            source: 'recovery',
            priority: warning.priority,
          ),
        ),
      );
    }
    if (appearanceSnapshot != null) {
      signals.addAll(
        appearanceSnapshot.warnings.map(
          (warning) => TransformationSignal(
            title: warning.title,
            message: warning.message,
            source: 'appearance',
            priority: warning.priority,
          ),
        ),
      );
    }
    signals.sort((left, right) => left.priority.compareTo(right.priority));
    return List<TransformationSignal>.unmodifiable(signals);
  }

  List<TransformationRecommendation> _recommendations({
    required ExecutionPlan plan,
    required DisciplineSnapshot disciplineSnapshot,
    required HealthSummary healthSummary,
    required NutritionSummary nutritionSummary,
    required TransformationReadiness readiness,
    AppearanceSnapshot? appearanceSnapshot,
    RecoverySnapshot? recoverySnapshot,
  }) {
    final recommendations = <TransformationRecommendation>[];
    recommendations.addAll(
      disciplineSnapshot.recommendations.map(
        (message) => TransformationRecommendation(
          title: 'Discipline',
          message: message,
          priority: 1,
        ),
      ),
    );
    recommendations.addAll(
      healthSummary.recommendations.map(
        (message) => TransformationRecommendation(
          title: 'Health',
          message: message,
          priority: 1,
        ),
      ),
    );
    recommendations.addAll(
      nutritionSummary.recommendations.map(
        (item) => TransformationRecommendation(
          title: item.title,
          message: item.message,
          priority: item.priority + 1,
        ),
      ),
    );
    if (recoverySnapshot != null) {
      recommendations.addAll(
        recoverySnapshot.recommendations.map(
          (item) => TransformationRecommendation(
            title: item.title,
            message: item.message,
            priority: item.priority,
          ),
        ),
      );
    }
    if (appearanceSnapshot != null) {
      recommendations.addAll(
        appearanceSnapshot.recommendations.map(
          (item) => TransformationRecommendation(
            title: item.title,
            message: item.message,
            priority: item.priority == 0 ? 0 : item.priority - 1,
          ),
        ),
      );
    }
    recommendations.add(
      TransformationRecommendation(
        title: 'Readiness',
        message: readiness.message,
        priority: 2,
      ),
    );
    recommendations.add(
      TransformationRecommendation(
        title: 'Journey alignment',
        message:
            'Day ${plan.journeyState.currentDayNumber}: keep ${plan.mission.focusArea} aligned with today.',
        priority: 3,
      ),
    );
    recommendations.sort(
      (left, right) => left.priority.compareTo(right.priority),
    );
    return List<TransformationRecommendation>.unmodifiable(
      recommendations.take(6),
    );
  }
}

DateTime _parseLocalDate(String value) {
  final parts = value.split('-').map(int.parse).toList(growable: false);
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

String _localDate(DateTime value) {
  final utc = DateTime.utc(value.year, value.month, value.day);
  return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
}
