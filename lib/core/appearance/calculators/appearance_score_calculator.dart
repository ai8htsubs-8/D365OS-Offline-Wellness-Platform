import '../knowledge/appearance_knowledge.dart';
import '../models/appearance_models.dart';
import '../templates/appearance_templates.dart';

final class AppearanceScoreCalculator {
  const AppearanceScoreCalculator();

  AppearanceScore calculate({
    required String localDate,
    required List<AppearanceRoutineLog> logs,
    required List<AppearanceRoutineLog> recentLogs,
    required ProgressPhotoSession photoSession,
    required BuzzCutSchedule buzzCutSchedule,
  }) {
    final completed = logs.where((log) => log.completed).toList();
    final beard = _categoryScore(completed, AppearanceCategory.beard);
    final skin = _categoryScore(completed, AppearanceCategory.skin);
    final scalp = _categoryScore(completed, AppearanceCategory.scalp);
    final buzzCut = _buzzCutScore(buzzCutSchedule);
    final routineCompletion = _routineCompletion(
      localDate: localDate,
      completed: completed,
    );
    final consistency = _consistency(recentLogs);
    final photoCompliance = _photoCompliance(photoSession);
    final overall = _score(
      (beard * 0.18) +
          (buzzCut * 0.18) +
          (skin * 0.18) +
          (scalp * 0.16) +
          (photoCompliance * 0.12) +
          (routineCompletion * 0.12) +
          (consistency * 0.06),
    );
    return AppearanceScore(
      overall: overall,
      routineCompletion: routineCompletion,
      consistency: consistency,
      photoCompliance: photoCompliance,
      buzzCut: buzzCut,
      beard: beard,
      skinRoutineCompletion: skin,
      scalpRoutineCompletion: scalp,
    );
  }

  double _categoryScore(
    List<AppearanceRoutineLog> completed,
    AppearanceCategory category,
  ) {
    final routines = AppearanceKnowledgeBase.byCategory(category);
    if (routines.isEmpty) {
      return 0;
    }
    final actions = completed
        .where((log) => log.category == category)
        .map((log) => log.action)
        .toSet();
    final matched = routines.where((routine) {
      return actions.contains(routine.action);
    }).length;
    return _score((matched / routines.length) * 100);
  }

  double _routineCompletion({
    required String localDate,
    required List<AppearanceRoutineLog> completed,
  }) {
    final tasks = AppearanceRoutineTemplates.coreTasksForDate(localDate);
    if (tasks.isEmpty) {
      return 0;
    }
    final completedKeys = completed
        .map((log) => '${log.category.name}:${log.action}')
        .toSet();
    final done = tasks.where((task) {
      return completedKeys.contains('${task.category.name}:${task.action}');
    }).length;
    return _score((done / tasks.length) * 100);
  }

  double _consistency(List<AppearanceRoutineLog> recentLogs) {
    final completed = recentLogs.where((log) => log.completed).length;
    return _score((completed / 21) * 100);
  }

  double _photoCompliance(ProgressPhotoSession session) {
    final types = session.photos.map((photo) => photo.photoType).toSet();
    return _score((types.length / AppearancePhotoType.values.length) * 100);
  }

  double _buzzCutScore(BuzzCutSchedule schedule) {
    if (schedule.lastCutDate == null) {
      return 0;
    }
    if (!schedule.isOverdue) {
      return 100;
    }
    return _score(100 - (schedule.daysOverdue * 10));
  }

  double _score(double value) => value.clamp(0, 100).toDouble();
}
