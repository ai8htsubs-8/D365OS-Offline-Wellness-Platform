import '../../database/models/model_helpers.dart';
import '../calculators/appearance_score_calculator.dart';
import '../models/appearance_models.dart';
import '../recommendations/appearance_recommendation_generator.dart';
import '../repositories/appearance_progress_photo_repository.dart';
import '../repositories/appearance_routine_log_repository.dart';
import '../repositories/appearance_snapshot_repository.dart';
import '../templates/appearance_templates.dart';
import '../validators/appearance_validator.dart';
import '../../profile/repositories/user_profile_repository.dart';
import '../../profile/models/profile_models.dart';
import '../../profile/personalization/personalization_engine_service.dart';

final class AppearanceEngineService {
  const AppearanceEngineService({
    required this.snapshotRepository,
    required this.routineLogRepository,
    required this.photoRepository,
    this.validator = const AppearanceValidator(),
    this.calculator = const AppearanceScoreCalculator(),
    this.recommendationGenerator = const AppearanceRecommendationGenerator(),
    this.profileRepository,
    this.personalization = const PersonalizationEngineService(),
  });

  final AppearanceSnapshotRepository snapshotRepository;
  final AppearanceRoutineLogRepository routineLogRepository;
  final AppearanceProgressPhotoRepository photoRepository;
  final AppearanceValidator validator;
  final AppearanceScoreCalculator calculator;
  final AppearanceRecommendationGenerator recommendationGenerator;
  final UserProfileRepository? profileRepository;
  final PersonalizationEngineService personalization;

  Future<AppearanceSnapshot> loadTodaySnapshot({DateTime? today}) {
    return generateSnapshot(
      localDate: localDate(today ?? DateTime.now().toUtc()),
    );
  }

  Future<AppearanceSnapshot> generateSnapshot({
    required String localDate,
  }) async {
    validator.localDate(localDate);
    final logs = await routineLogRepository.getByDate(localDate);
    final start = _localDate(
      _parseLocalDate(localDate).subtract(const Duration(days: 6)),
    );
    final recentLogs = await routineLogRepository.getRange(start, localDate);
    final photoSession = await loadProgressPhotoSession(localDate: localDate);
    final schedule = await calculateBuzzCutSchedule(localDate: localDate);
    final score = calculator.calculate(
      localDate: localDate,
      logs: logs,
      recentLogs: recentLogs,
      photoSession: photoSession,
      buzzCutSchedule: schedule,
    );
    final profile = await profileRepository?.getActive();
    final context = profile == null ? null : personalization.context(profile);
    final warnings = recommendationGenerator.warnings(
      score: score,
      buzzCutSchedule: schedule,
      personalization: context,
    );
    final recommendations = recommendationGenerator.recommendations(
      score: score,
      buzzCutSchedule: schedule,
      personalization: context,
    );
    final snapshot = AppearanceSnapshot(
      localDate: localDate,
      score: score,
      beardProfile: await _beardProfile(localDate, score),
      buzzCutSchedule: schedule,
      skinProfile: await _skinProfile(localDate, score, warnings),
      scalpProfile: await _scalpProfile(localDate, score, warnings),
      progressPhotoSession: photoSession,
      recommendations: recommendations,
      warnings: warnings,
    );
    final saved = await snapshotRepository.save(snapshot);
    return snapshot.copyWith(id: saved.id, updatedAt: saved.updatedAt);
  }

  Future<AppearanceRoutineLog> completeRoutine({
    required String localDate,
    required AppearanceCategory category,
    required String action,
    String? notes,
  }) async {
    validator.routine(localDate: localDate, category: category, action: action);
    final profile = await profileRepository?.getActive();
    if (profile != null && !_moduleEnabled(profile, category)) {
      throw StateError('Appearance module is disabled for this profile.');
    }
    final log = await routineLogRepository.create(
      AppearanceRoutineLog(
        localDate: localDate,
        category: category,
        action: action,
        notes: notes,
      ),
    );
    await generateSnapshot(localDate: localDate);
    return log;
  }

  Future<AppearanceRoutineLog> recordBuzzCut({
    required String localDate,
    String? notes,
  }) {
    return completeRoutine(
      localDate: localDate,
      category: AppearanceCategory.buzzCut,
      action: 'one_guard_cut',
      notes: notes,
    );
  }

  Future<BuzzCutSchedule> calculateBuzzCutSchedule({
    required String localDate,
    int intervalDays = 14,
  }) async {
    validator.localDate(localDate);
    validator.intervalDays(intervalDays);
    final profile = await profileRepository?.getActive();
    if (profile != null &&
        !profile.appearanceModules.contains(AppearanceModule.buzzCut)) {
      return BuzzCutSchedule(
        recommendedIntervalDays: intervalDays,
        isOverdue: false,
        daysOverdue: 0,
        daysUntilDue: 0,
      );
    }
    final latest = await routineLogRepository.latestForAction(
      category: AppearanceCategory.buzzCut,
      action: 'one_guard_cut',
      throughDate: localDate,
    );
    if (latest == null) {
      return BuzzCutSchedule(
        recommendedIntervalDays: intervalDays,
        isOverdue: true,
        daysOverdue: 0,
        daysUntilDue: 0,
      );
    }
    final today = _parseLocalDate(localDate);
    final lastCut = _parseLocalDate(latest.localDate);
    final nextCut = lastCut.add(Duration(days: intervalDays));
    final delta = today.difference(nextCut).inDays;
    return BuzzCutSchedule(
      lastCutDate: latest.localDate,
      recommendedIntervalDays: intervalDays,
      nextCutDate: _localDate(nextCut),
      isOverdue: delta > 0,
      daysOverdue: delta > 0 ? delta : 0,
      daysUntilDue: delta < 0 ? delta.abs() : 0,
    );
  }

  Future<AppearanceProgressPhoto> saveProgressPhoto({
    required String localDate,
    required AppearancePhotoType photoType,
    required String filePath,
    String? notes,
  }) async {
    validator.photo(
      localDate: localDate,
      photoType: photoType,
      filePath: filePath,
    );
    final created = await photoRepository.create(
      AppearanceProgressPhoto(
        localDate: localDate,
        photoType: photoType,
        filePath: filePath,
        notes: notes,
      ),
    );
    await generateSnapshot(localDate: localDate);
    return created;
  }

  Future<AppearanceProgressPhoto> replaceProgressPhoto({
    required int id,
    required String filePath,
    String? notes,
  }) async {
    if (filePath.trim().isEmpty ||
        filePath.toLowerCase().startsWith('http://') ||
        filePath.toLowerCase().startsWith('https://')) {
      throw ArgumentError('Progress photos must use local file paths');
    }
    final updated = await photoRepository.replace(
      id: id,
      filePath: filePath,
      notes: notes,
    );
    await generateSnapshot(localDate: updated.localDate);
    return updated;
  }

  Future<void> deleteProgressPhoto(int id) async {
    final existing = await photoRepository.getById(id);
    await photoRepository.delete(id);
    if (existing != null) {
      await generateSnapshot(localDate: existing.localDate);
    }
  }

  Future<ProgressPhotoSession> loadProgressPhotoSession({
    required String localDate,
  }) async {
    validator.localDate(localDate);
    final photos = await photoRepository.getByDate(localDate);
    return ProgressPhotoSession(
      localDate: localDate,
      photos: List<AppearanceProgressPhoto>.unmodifiable(photos),
    );
  }

  Future<List<AppearanceTask>> planningTasksForDate({
    required String localDate,
  }) async {
    validator.localDate(localDate);
    final profile = await profileRepository?.getActive();
    if (profile != null) {
      final context = personalization.context(profile);
      return AppearanceRoutineTemplates.coreTasksForDate(localDate)
          .where(
            (task) => context.allowsAppearanceWork(
              '${task.title} ${task.action} ${task.description}',
            ),
          )
          .where((task) => _moduleEnabled(profile, task.category))
          .toList(growable: false);
    }
    return AppearanceRoutineTemplates.coreTasksForDate(localDate);
  }

  bool _moduleEnabled(UserProfile profile, AppearanceCategory category) {
    return switch (category) {
      AppearanceCategory.beard => profile.appearanceModules.contains(
        AppearanceModule.beard,
      ),
      AppearanceCategory.buzzCut => profile.appearanceModules.contains(
        AppearanceModule.buzzCut,
      ),
      AppearanceCategory.scalp => profile.appearanceModules.contains(
        AppearanceModule.scalp,
      ),
      AppearanceCategory.skin => profile.appearanceModules.contains(
        AppearanceModule.skin,
      ),
      _ => true,
    };
  }

  Future<AppearanceSnapshot> refreshSnapshotAfterRoutineChange({
    required String localDate,
  }) {
    return generateSnapshot(localDate: localDate);
  }

  Future<BeardProfile> _beardProfile(
    String localDate,
    AppearanceScore score,
  ) async {
    final trim = await routineLogRepository.latestForAction(
      category: AppearanceCategory.beard,
      action: 'trim',
      throughDate: localDate,
    );
    final lineUp = await routineLogRepository.latestForAction(
      category: AppearanceCategory.beard,
      action: 'line_up',
      throughDate: localDate,
    );
    return BeardProfile(
      score: score.beard,
      lastTrimDate: trim?.localDate,
      lastLineUpDate: lineUp?.localDate,
      recommendations: score.beard >= 70
          ? const <String>[]
          : const <String>['Tighten trim, line-up, wash, oil, and brush.'],
    );
  }

  Future<SkinProfile> _skinProfile(
    String localDate,
    AppearanceScore score,
    List<AppearanceWarning> warnings,
  ) async {
    final faceWash = await routineLogRepository.latestForAction(
      category: AppearanceCategory.skin,
      action: 'face_wash',
      throughDate: localDate,
    );
    final sunscreen = await routineLogRepository.latestForAction(
      category: AppearanceCategory.skin,
      action: 'sunscreen',
      throughDate: localDate,
    );
    return SkinProfile(
      score: score.skinRoutineCompletion,
      lastFaceWashDate: faceWash?.localDate,
      lastSunscreenDate: sunscreen?.localDate,
      warnings: warnings
          .map((warning) => warning.message)
          .toList(growable: false),
    );
  }

  Future<ScalpProfile> _scalpProfile(
    String localDate,
    AppearanceScore score,
    List<AppearanceWarning> warnings,
  ) async {
    final wash = await routineLogRepository.latestForAction(
      category: AppearanceCategory.scalp,
      action: 'wash',
      throughDate: localDate,
    );
    final massage = await routineLogRepository.latestForAction(
      category: AppearanceCategory.scalp,
      action: 'massage',
      throughDate: localDate,
    );
    return ScalpProfile(
      score: score.scalpRoutineCompletion,
      lastWashDate: wash?.localDate,
      lastMassageDate: massage?.localDate,
      warnings: warnings
          .map((warning) => warning.message)
          .toList(growable: false),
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
