import '../models/planning_models.dart';
import 'daily_planning_coordinator.dart';

final class PlanningService {
  const PlanningService({required this.coordinator});

  final DailyPlanningCoordinator coordinator;

  Future<ExecutionPlan> ensureTodayPlan({DateTime? today}) {
    return coordinator.ensurePlan(today: today);
  }
}
