import '../../database/repositories/app_settings_repository.dart';
import '../../knowledge/repositories/knowledge_repository.dart';
import '../models/planning_models.dart';

final class JourneyStateService {
  const JourneyStateService({
    required this.settingsRepository,
    required this.knowledgeRepository,
  });

  final AppSettingsRepository settingsRepository;
  final KnowledgeRepository knowledgeRepository;

  Future<void> saveJourneyStartDate(DateTime startDate) async {
    await settingsRepository.setValue(
      'journey_start_date',
      localDateFromDateTime(startDate),
      valueType: 'date',
    );
  }

  Future<JourneyState> load({DateTime? today}) async {
    final todayDate = _dateOnly(today ?? DateTime.now().toUtc());
    final rawStart = await settingsRepository.getValue('journey_start_date');
    final startDate = rawStart == null
        ? todayDate
        : DateTime.parse(rawStart).toUtc();
    final dayDifference = todayDate.difference(startDate).inDays;
    final currentDayNumber = dayDifference + 1;
    final boundedDay = currentDayNumber.clamp(1, 365).toInt();
    final phase = knowledgeRepository.phaseForDay(boundedDay);
    final phaseDay = (boundedDay - phase.startDay) + 1;
    final phaseLength = (phase.endDay - phase.startDay) + 1;
    final status = currentDayNumber < 1
        ? JourneyStatus.notStarted
        : currentDayNumber > 365
        ? JourneyStatus.completed
        : JourneyStatus.active;

    return JourneyState(
      journeyStartDate: startDate,
      today: todayDate,
      currentDayNumber: boundedDay,
      currentPhase: phase,
      daysCompleted: currentDayNumber <= 0 ? 0 : boundedDay - 1,
      daysRemaining: currentDayNumber > 365 ? 0 : 365 - boundedDay,
      phaseProgress: phaseDay / phaseLength,
      overallProgress: boundedDay / 365,
      journeyStatus: status,
    );
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);
}
