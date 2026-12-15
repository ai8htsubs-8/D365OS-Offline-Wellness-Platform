import '../../database/models/ritual_task_model.dart';
import '../../database/repositories/ritual_task_repository.dart';

final class ExecutionService {
  const ExecutionService({required this.taskRepository});

  final RitualTaskRepository taskRepository;

  Future<List<RitualTaskModel>> tasksForDate(String localDate) {
    return taskRepository.getByDate(localDate);
  }
}
