import '../generator/task_template_generator.dart';
import '../models/knowledge_models.dart';
import '../repositories/knowledge_repository.dart';
import '../validation/knowledge_validator.dart';

final class KnowledgeService {
  KnowledgeService({
    required this.repository,
    TaskTemplateGenerator? taskTemplateGenerator,
  }) : taskTemplateGenerator = taskTemplateGenerator ?? TaskTemplateGenerator();

  final KnowledgeRepository repository;
  final TaskTemplateGenerator taskTemplateGenerator;

  KnowledgeLibrary loadValidatedLibrary() {
    final library = repository.load();
    final validation = KnowledgeValidator.validateLibrary(library);
    if (!validation.isValid) {
      throw StateError(
        validation.issues
            .map((issue) => '${issue.code}: ${issue.message}')
            .join('\n'),
      );
    }
    return library;
  }

  List<TaskTemplate> generateTemplatesForDay({
    required int dayNumber,
    required String routineIdentifier,
    required String missionIdentifier,
  }) {
    return taskTemplateGenerator.generate(
      habits: repository.habitsById,
      routine: repository.routineById(routineIdentifier),
      phase: repository.phaseForDay(dayNumber),
      mission: repository.missionById(missionIdentifier),
    );
  }
}
