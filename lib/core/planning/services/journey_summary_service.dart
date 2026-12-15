import '../models/planning_models.dart';
import 'journey_state_service.dart';

final class JourneySummaryService {
  const JourneySummaryService({required this.journeyStateService});

  final JourneyStateService journeyStateService;

  Future<JourneyState> summary({DateTime? today}) {
    return journeyStateService.load(today: today);
  }
}
