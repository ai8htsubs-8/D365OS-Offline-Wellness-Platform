import '../../appearance/appearance.dart';
import '../../discipline/discipline.dart';
import '../../exercise/exercise.dart' as exercise;
import '../../health_engine/health_engine.dart';
import '../../nutrition/nutrition.dart';
import '../../recovery/recovery.dart';
import '../../transformation/transformation.dart';
import '../calculators/insight_summary_generator.dart';
import '../calculators/insights_trend_calculator.dart';
import '../models/insight_models.dart';
import '../patterns/insight_pattern_detector.dart';
import '../recommendations/insight_recommendation_generator.dart';
import '../repositories/insight_snapshot_repository.dart';
import '../validators/insight_snapshot_validator.dart';

final class InsightsEngineService {
  const InsightsEngineService({
    required this.disciplineRepository,
    required this.recoveryRepository,
    required this.appearanceRepository,
    required this.transformationRepository,
    required this.nutritionRepository,
    required this.healthEngineService,
    required this.snapshotRepository,
    this.workoutRepository,
    this.trendCalculator = const InsightsTrendCalculator(),
    this.patternDetector = const InsightPatternDetector(),
    this.summaryGenerator = const InsightSummaryGenerator(),
    this.recommendationGenerator = const InsightRecommendationGenerator(),
    this.warningGenerator = const InsightWarningGenerator(),
    this.validator = const InsightSnapshotValidator(),
  });

  final DisciplineSnapshotRepository disciplineRepository;
  final RecoverySnapshotRepository recoveryRepository;
  final AppearanceSnapshotRepository appearanceRepository;
  final TransformationSnapshotRepository transformationRepository;
  final NutritionEngineRepository nutritionRepository;
  final HealthEngineService healthEngineService;
  final exercise.WorkoutSessionRepository? workoutRepository;
  final InsightSnapshotRepository snapshotRepository;
  final InsightsTrendCalculator trendCalculator;
  final InsightPatternDetector patternDetector;
  final InsightSummaryGenerator summaryGenerator;
  final InsightRecommendationGenerator recommendationGenerator;
  final InsightWarningGenerator warningGenerator;
  final InsightSnapshotValidator validator;

  Future<InsightSnapshot> loadTodaySnapshot({DateTime? today}) {
    return generateSnapshot(
      localDate: _localDate(today ?? DateTime.now().toUtc()),
    );
  }

  Future<InsightSnapshot> generateSnapshot({required String localDate}) async {
    validator.localDate(localDate);
    final dates = _dateWindow(localDate, 30);
    final sevenDates = dates.length <= 7
        ? dates
        : dates.sublist(dates.length - 7);
    final startDate = dates.first;
    final discipline = await disciplineRepository.getRange(
      startDate,
      localDate,
    );
    final recovery = await recoveryRepository.getRange(startDate, localDate);
    final appearance = await appearanceRepository.getRange(
      startDate,
      localDate,
    );
    final transformation = await transformationRepository.getRange(
      startDate,
      localDate,
    );
    final health = <HealthSummary>[];
    for (final date in dates) {
      health.add(await healthEngineService.loadSummary(localDate: date));
    }
    final nutritionLogs = await nutritionRepository.getLogsRange(
      startDate,
      localDate,
    );
    final workoutScores = await _workoutAdherenceScores(sevenDates);
    final input = InsightPatternInput(
      disciplineScores: discipline
          .map((item) => item.overallScore)
          .toList(growable: false),
      hydrationScores: health
          .map((item) => item.waterCompletionPercent * 100)
          .toList(growable: false),
      recoveryScores: recovery
          .map((item) => item.score.overall)
          .toList(growable: false),
      smokingCounts: health
          .map((item) => item.cigaretteCount.toDouble())
          .toList(growable: false),
      workoutAdherenceScores: workoutScores,
      nutritionScores: _nutritionScores(dates, nutritionLogs),
      appearanceScores: appearance
          .map((item) => item.score.overall)
          .toList(growable: false),
      sleepScores: health
          .map((item) => item.sleepCompletionPercent * 100)
          .toList(growable: false),
      transformationScores: transformation
          .map((item) => item.overallTransformationScore)
          .toList(growable: false),
      journeyConsistencyScores: discipline
          .map(
            (item) => ((item.currentStreak.clamp(0, 7) / 7) * 100).toDouble(),
          )
          .toList(growable: false),
      movementScores: health
          .map((item) => item.stepsCompletionPercent * 100)
          .toList(growable: false),
    );
    final patterns = patternDetector.detect(input);
    final insights = _insights(patterns);
    final transformationScores = transformation
        .map((item) => item.overallTransformationScore)
        .toList(growable: false);
    final sevenScores = transformationScores.length <= 7
        ? transformationScores
        : transformationScores.sublist(transformationScores.length - 7);
    final currentStreak = discipline.isEmpty
        ? 0
        : discipline.last.currentStreak;
    final summary = summaryGenerator.summary(
      localDate: localDate,
      sevenDayTrend: trendCalculator.direction(sevenScores),
      thirtyDayTrend: trendCalculator.direction(transformationScores),
      currentStreak: currentStreak,
      patterns: patterns,
    );
    final warnings = warningGenerator.warnings(patterns);
    final recommendations = recommendationGenerator.recommendations(patterns);
    final snapshot = InsightSnapshot(
      localDate: localDate,
      insights: insights,
      patterns: patterns,
      summary: summary,
      warnings: warnings,
      recommendations: recommendations,
    );
    return persistSnapshot(snapshot);
  }

  Future<InsightSnapshot> persistSnapshot(InsightSnapshot snapshot) {
    return snapshotRepository.save(snapshot);
  }

  List<Insight> _insights(List<InsightPattern> patterns) {
    if (patterns.isEmpty) {
      return const <Insight>[
        Insight(
          title: 'Consistency',
          message: 'No material pattern changes detected.',
          category: InsightCategory.consistency,
          severity: InsightSeverity.info,
          trend: InsightTrend.stable,
          priority: 5,
        ),
      ];
    }
    final items = patterns
        .map(
          (pattern) => Insight(
            title: _title(pattern.category),
            message: pattern.message,
            category: pattern.category,
            severity: pattern.severity,
            trend: pattern.trend,
            priority: _priority(pattern.severity),
          ),
        )
        .toList(growable: false);
    return List<Insight>.unmodifiable(items.take(8));
  }

  int _priority(InsightSeverity severity) {
    return switch (severity) {
      InsightSeverity.critical => 0,
      InsightSeverity.high => 1,
      InsightSeverity.medium => 2,
      InsightSeverity.low => 3,
      InsightSeverity.info => 4,
    };
  }

  Future<List<double>> _workoutAdherenceScores(List<String> dates) async {
    final repository = workoutRepository;
    if (repository == null) {
      return const <double>[];
    }
    final scores = <double>[];
    for (final date in dates) {
      final sessions = await repository.getSessionsByDate(date);
      if (sessions.isEmpty) {
        scores.add(0);
        continue;
      }
      final completed = sessions
          .where(
            (item) => item.status == exercise.WorkoutSessionStatus.completed,
          )
          .length;
      scores.add((completed / sessions.length) * 100);
    }
    return List<double>.unmodifiable(scores);
  }

  List<double> _nutritionScores(List<String> dates, List<MealLog> logs) {
    return dates
        .map((date) {
          final dayLogs = logs
              .where((item) => item.localDate == date)
              .toList(growable: false);
          if (dayLogs.isEmpty) {
            return 0.0;
          }
          final macros = dayLogs.fold<MacroSummary>(
            MacroSummary.zero,
            (sum, item) => sum + item.macros,
          );
          final calorieScore = ((macros.calories / 1800) * 45).clamp(0, 45);
          final proteinScore = ((macros.proteinG / 100) * 55).clamp(0, 55);
          return (calorieScore + proteinScore).toDouble();
        })
        .toList(growable: false);
  }

  List<String> _dateWindow(String localDate, int days) {
    final end = _parseLocalDate(localDate);
    return List<String>.generate(days, (index) {
      final offset = days - index - 1;
      return _localDate(end.subtract(Duration(days: offset)));
    });
  }

  String _title(InsightCategory category) {
    final value = category.name;
    return '${value[0].toUpperCase()}${value.substring(1)}';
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
