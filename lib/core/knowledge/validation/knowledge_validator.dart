import '../models/knowledge_models.dart';

final class KnowledgeValidator {
  const KnowledgeValidator._();

  static KnowledgeValidationResult validateLibrary(KnowledgeLibrary library) {
    var result = KnowledgeValidationResult.valid()
        .merge(
          _validateItems(
            library.habits,
            (item) => item.identifier,
            (item) => item.validate(),
          ),
        )
        .merge(
          _validateItems(
            library.routines,
            (item) => item.identifier,
            (item) => item.validate(),
          ),
        )
        .merge(
          _validateItems(
            library.rules,
            (item) => item.identifier,
            (item) => item.validate(),
          ),
        )
        .merge(
          _validateItems(
            library.missions,
            (item) => item.identifier,
            (item) => item.validate(),
          ),
        )
        .merge(
          _validateItems(
            library.recommendations,
            (item) => item.identifier,
            (item) => item.validate(),
          ),
        )
        .merge(
          _validateItems(
            library.taskTemplates,
            (item) => item.identifier,
            (item) => item.validate(),
          ),
        )
        .merge(
          _validateItems(
            library.scoring,
            (item) => item.identifier,
            (item) => item.validate(),
          ),
        )
        .merge(
          _validateItems(
            library.phases,
            (item) => item.phaseNumber.toString(),
            (item) => item.validate(),
          ),
        )
        .merge(validatePhaseRanges(library.phases));

    final habitIds = library.habits.map((item) => item.identifier).toSet();
    final recommendationIds = library.recommendations
        .map((item) => item.identifier)
        .toSet();
    result = result
        .merge(validateRoutines(library.routines, habitIdentifiers: habitIds))
        .merge(validateMissions(library.missions, habitIdentifiers: habitIds))
        .merge(
          validateTaskTemplates(
            library.taskTemplates,
            habitIdentifiers: habitIds,
          ),
        )
        .merge(
          validateRules(
            library.rules,
            recommendationIdentifiers: recommendationIds,
          ),
        )
        .merge(validatePhases(library.phases, habitIdentifiers: habitIds));
    return result;
  }

  static KnowledgeValidationResult validateRoutines(
    List<RoutineDefinition> routines, {
    required Set<String> habitIdentifiers,
  }) {
    final issues = <KnowledgeValidationIssue>[];
    for (final routine in routines) {
      for (final habitIdentifier in routine.habitIdentifiers) {
        if (!habitIdentifiers.contains(habitIdentifier)) {
          issues.add(
            KnowledgeValidationIssue(
              code: 'invalid_routine_habit_reference',
              message:
                  'Routine ${routine.identifier} references missing habit $habitIdentifier.',
            ),
          );
        }
      }
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  static KnowledgeValidationResult validateMissions(
    List<MissionTemplate> missions, {
    required Set<String> habitIdentifiers,
  }) {
    final issues = <KnowledgeValidationIssue>[];
    for (final mission in missions) {
      for (final habitIdentifier in mission.habitIdentifiers) {
        if (!habitIdentifiers.contains(habitIdentifier)) {
          issues.add(
            KnowledgeValidationIssue(
              code: 'invalid_mission_habit_reference',
              message:
                  'Mission ${mission.identifier} references missing habit $habitIdentifier.',
            ),
          );
        }
      }
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  static KnowledgeValidationResult validateTaskTemplates(
    List<TaskTemplate> templates, {
    required Set<String> habitIdentifiers,
  }) {
    final issues = <KnowledgeValidationIssue>[];
    for (final template in templates) {
      final habitIdentifier = template.habitIdentifier;
      if (habitIdentifier != null &&
          !habitIdentifiers.contains(habitIdentifier)) {
        issues.add(
          KnowledgeValidationIssue(
            code: 'invalid_task_habit_reference',
            message:
                'Task template ${template.identifier} references missing habit $habitIdentifier.',
          ),
        );
      }
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  static KnowledgeValidationResult validateRecommendations(
    List<RecommendationTemplate> recommendations,
  ) {
    return _validateItems(
      recommendations,
      (item) => item.identifier,
      (item) => item.validate(),
    );
  }

  static KnowledgeValidationResult validateRules(
    List<RuleTemplate> rules, {
    required Set<String> recommendationIdentifiers,
  }) {
    final issues = <KnowledgeValidationIssue>[];
    for (final rule in rules) {
      for (final recommendationIdentifier in rule.recommendationIdentifiers) {
        if (!recommendationIdentifiers.contains(recommendationIdentifier)) {
          issues.add(
            KnowledgeValidationIssue(
              code: 'invalid_rule_recommendation_reference',
              message:
                  'Rule ${rule.identifier} references missing recommendation $recommendationIdentifier.',
            ),
          );
        }
      }
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  static KnowledgeValidationResult validatePhases(
    List<PhaseDefinition> phases, {
    required Set<String> habitIdentifiers,
  }) {
    final issues = <KnowledgeValidationIssue>[];
    for (final phase in phases) {
      for (final habitIdentifier in phase.priorityHabitIdentifiers) {
        if (!habitIdentifiers.contains(habitIdentifier)) {
          issues.add(
            KnowledgeValidationIssue(
              code: 'invalid_phase_habit_reference',
              message:
                  'Phase ${phase.phaseNumber} references missing habit $habitIdentifier.',
            ),
          );
        }
      }
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  static KnowledgeValidationResult validatePhaseRanges(
    List<PhaseDefinition> phases,
  ) {
    final issues = <KnowledgeValidationIssue>[];
    final sorted = [...phases]
      ..sort((a, b) => a.startDay.compareTo(b.startDay));
    var expectedStart = 1;
    for (final phase in sorted) {
      if (phase.startDay != expectedStart) {
        issues.add(
          KnowledgeValidationIssue(
            code: 'invalid_phase_sequence',
            message:
                'Phase ${phase.phaseNumber} starts at ${phase.startDay}; expected $expectedStart.',
          ),
        );
      }
      expectedStart = phase.endDay + 1;
    }
    if (sorted.isEmpty || sorted.last.endDay != 365) {
      issues.add(
        const KnowledgeValidationIssue(
          code: 'invalid_phase_coverage',
          message: 'Phase definitions must cover days 1-365.',
        ),
      );
    }
    return KnowledgeValidationResult.invalid(issues);
  }

  static KnowledgeValidationResult _validateItems<T>(
    List<T> items,
    String Function(T item) identifierOf,
    KnowledgeValidationResult Function(T item) validateItem,
  ) {
    final issues = <KnowledgeValidationIssue>[];
    final seen = <String>{};
    for (final item in items) {
      final identifier = identifierOf(item);
      if (!seen.add(identifier)) {
        issues.add(
          KnowledgeValidationIssue(
            code: 'duplicate_identifier',
            message: 'Duplicate knowledge identifier: $identifier.',
          ),
        );
      }
      issues.addAll(validateItem(item).issues);
    }
    return KnowledgeValidationResult.invalid(issues);
  }
}
