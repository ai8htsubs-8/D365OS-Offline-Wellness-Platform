import '../definitions/default_knowledge_library.dart';
import '../models/knowledge_models.dart';

abstract interface class KnowledgeRepository {
  KnowledgeLibrary load();
  Map<String, HabitDefinition> get habitsById;
  HabitDefinition habitById(String identifier);
  RoutineDefinition routineById(String identifier);
  MissionTemplate missionById(String identifier);
  RecommendationTemplate recommendationById(String identifier);
  ScoringDefinition scoringFor(ScoreCategory category);
  PhaseDefinition phaseForDay(int dayNumber);
}

final class DefaultKnowledgeRepository implements KnowledgeRepository {
  DefaultKnowledgeRepository({KnowledgeLibrary? library})
    : _library = library ?? defaultKnowledgeLibrary();

  final KnowledgeLibrary _library;

  @override
  KnowledgeLibrary load() => _library;

  @override
  Map<String, HabitDefinition> get habitsById => _library.habitsById;

  @override
  HabitDefinition habitById(String identifier) {
    return _singleById(_library.habits, identifier, 'habit');
  }

  @override
  RoutineDefinition routineById(String identifier) {
    return _singleById(_library.routines, identifier, 'routine');
  }

  @override
  MissionTemplate missionById(String identifier) {
    return _singleById(_library.missions, identifier, 'mission');
  }

  @override
  RecommendationTemplate recommendationById(String identifier) {
    return _singleById(_library.recommendations, identifier, 'recommendation');
  }

  @override
  ScoringDefinition scoringFor(ScoreCategory category) {
    return _library.scoring.firstWhere(
      (item) => item.category == category,
      orElse: () =>
          throw StateError('Unknown scoring category: ${category.name}'),
    );
  }

  @override
  PhaseDefinition phaseForDay(int dayNumber) {
    if (dayNumber < 1 || dayNumber > 365) {
      throw RangeError.range(dayNumber, 1, 365, 'dayNumber');
    }
    return _library.phases.firstWhere((phase) => phase.containsDay(dayNumber));
  }

  T _singleById<T>(List<T> items, String identifier, String label) {
    for (final item in items) {
      final itemId = switch (item) {
        HabitDefinition value => value.identifier,
        RoutineDefinition value => value.identifier,
        MissionTemplate value => value.identifier,
        RecommendationTemplate value => value.identifier,
        _ => null,
      };
      if (itemId == identifier) {
        return item;
      }
    }
    throw StateError('Unknown $label identifier: $identifier');
  }
}
