import 'package:d365_ritual_os/core/knowledge/generator/task_template_generator.dart';
import 'package:d365_ritual_os/core/knowledge/models/knowledge_models.dart';
import 'package:d365_ritual_os/core/knowledge/repositories/knowledge_repository.dart';
import 'package:d365_ritual_os/core/knowledge/validation/knowledge_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Knowledge Engine Foundation', () {
    late KnowledgeRepository repository;
    late KnowledgeLibrary library;

    setUp(() {
      repository = DefaultKnowledgeRepository();
      library = repository.load();
    });

    test('loads structured definitions for every knowledge area', () {
      expect(library.phases, hasLength(5));
      expect(library.habits.length, greaterThanOrEqualTo(16));
      expect(
        library.routines.map((item) => item.identifier),
        containsAll(<String>{
          'morning_routine',
          'office_routine',
          'evening_routine',
          'weekend_routine',
          'recovery_routine',
        }),
      );
      expect(library.rules.length, greaterThanOrEqualTo(8));
      expect(library.missions.length, greaterThanOrEqualTo(7));
      expect(library.recommendations.length, greaterThanOrEqualTo(6));
      expect(library.workouts, isNotEmpty);
      expect(library.meals, isNotEmpty);
      expect(library.hydration, isNotEmpty);
      expect(library.sleep, isNotEmpty);
      expect(library.smoking, isNotEmpty);
      expect(library.grooming, isNotEmpty);
      expect(library.scalpCare, isNotEmpty);
      expect(library.achievements, isNotEmpty);
      expect(
        library.scoring.map((item) => item.category),
        contains(ScoreCategory.overall),
      );
    });

    test('immutable models copy, serialize, compare, and validate', () {
      expect(
        HabitDefinition.fromJson(library.habits.first.toJson()),
        library.habits.first,
      );
      expect(
        RoutineDefinition.fromJson(library.routines.first.toJson()),
        library.routines.first,
      );
      expect(
        RuleTemplate.fromJson(library.rules.first.toJson()),
        library.rules.first,
      );
      expect(
        PhaseDefinition.fromJson(library.phases.first.toJson()),
        library.phases.first,
      );
      expect(
        RecommendationTemplate.fromJson(library.recommendations.first.toJson()),
        library.recommendations.first,
      );
      expect(
        WorkoutTemplate.fromJson(library.workouts.first.toJson()),
        library.workouts.first,
      );
      expect(
        MealTemplate.fromJson(library.meals.first.toJson()),
        library.meals.first,
      );
      expect(
        HydrationTemplate.fromJson(library.hydration.first.toJson()),
        library.hydration.first,
      );
      expect(
        SleepTemplate.fromJson(library.sleep.first.toJson()),
        library.sleep.first,
      );
      expect(
        SmokingTemplate.fromJson(library.smoking.first.toJson()),
        library.smoking.first,
      );
      expect(
        GroomingTemplate.fromJson(library.grooming.first.toJson()),
        library.grooming.first,
      );
      expect(
        ScalpCareTemplate.fromJson(library.scalpCare.first.toJson()),
        library.scalpCare.first,
      );
      expect(
        AchievementDefinition.fromJson(library.achievements.first.toJson()),
        library.achievements.first,
      );
      expect(
        ScoringDefinition.fromJson(library.scoring.first.toJson()),
        library.scoring.first,
      );
      expect(
        TaskTemplate.fromJson(library.taskTemplates.first.toJson()),
        library.taskTemplates.first,
      );
      expect(
        MissionTemplate.fromJson(library.missions.first.toJson()),
        library.missions.first,
      );

      expect(library.habits.first.copyWith(title: 'Updated').title, 'Updated');
      expect(library.phases.first.validate().isValid, isTrue);
      expect(library.taskTemplates.first.validate().isValid, isTrue);
    });

    test('phase day lookup maps the 365-day journey boundaries', () {
      expect(repository.phaseForDay(1).title, 'Foundation Reset');
      expect(repository.phaseForDay(30).title, 'Foundation Reset');
      expect(repository.phaseForDay(31).title, 'Discipline Build');
      expect(repository.phaseForDay(90).title, 'Discipline Build');
      expect(repository.phaseForDay(91).title, 'Strength & Fat Loss');
      expect(repository.phaseForDay(180).title, 'Strength & Fat Loss');
      expect(repository.phaseForDay(181).title, 'Performance Upgrade');
      expect(repository.phaseForDay(270).title, 'Performance Upgrade');
      expect(repository.phaseForDay(271).title, 'Maintenance & Identity');
      expect(repository.phaseForDay(365).title, 'Maintenance & Identity');
      expect(() => repository.phaseForDay(366), throwsRangeError);
    });

    test('validator detects duplicate identifiers and invalid references', () {
      final duplicateLibrary = library.copyWith(
        habits: <HabitDefinition>[...library.habits, library.habits.first],
      );
      final invalidRoutine = library.routines.first.copyWith(
        habitIdentifiers: <String>['missing_habit'],
      );
      final invalidLibrary = library.copyWith(
        routines: <RoutineDefinition>[invalidRoutine],
      );

      expect(
        KnowledgeValidator.validateLibrary(duplicateLibrary).isValid,
        isFalse,
      );
      expect(
        KnowledgeValidator.validateLibrary(invalidLibrary).isValid,
        isFalse,
      );
      expect(
        KnowledgeValidator.validateLibrary(
          invalidLibrary,
        ).issues.map((issue) => issue.code),
        contains('invalid_routine_habit_reference'),
      );
    });

    test(
      'task template generator creates tasks from habits, routines, phases, and missions',
      () {
        final generator = TaskTemplateGenerator();
        final routine = repository.routineById('morning_routine');
        final phase = repository.phaseForDay(1);
        final mission = repository.missionById('consistency_day');

        final tasks = generator.generate(
          habits: repository.habitsById,
          routine: routine,
          phase: phase,
          mission: mission,
        );

        expect(tasks, isNotEmpty);
        expect(tasks.every((task) => task.habitIdentifier != null), isTrue);
        expect(
          tasks.map((task) => task.source),
          contains(TaskTemplateSource.routine),
        );
        expect(
          tasks.map((task) => task.source),
          contains(TaskTemplateSource.phase),
        );
        expect(
          tasks.map((task) => task.source),
          contains(TaskTemplateSource.mission),
        );
        expect(tasks.map((task) => task.title), contains('Morning Water'));
      },
    );

    test(
      'template validation protects task and recommendation definitions',
      () {
        final invalidTemplate = library.taskTemplates.first.copyWith(
          habitIdentifier: 'unknown',
        );
        final result = KnowledgeValidator.validateTaskTemplates(<TaskTemplate>[
          invalidTemplate,
        ], habitIdentifiers: repository.habitsById.keys.toSet());

        expect(result.isValid, isFalse);
        expect(result.issues.single.code, 'invalid_task_habit_reference');
        expect(
          KnowledgeValidator.validateRecommendations(
            library.recommendations,
          ).isValid,
          isTrue,
        );
      },
    );

    test('repository exposes read-only knowledge collections', () {
      expect(
        () => library.habits.add(library.habits.first),
        throwsUnsupportedError,
      );
      expect(repository.habitById('morning_water').title, 'Morning Water');
      expect(
        repository.recommendationById('hydration_reminder').title,
        'Hydration reminder',
      );
      expect(
        repository.scoringFor(ScoreCategory.discipline).identifier,
        'score_discipline',
      );
    });
  });
}
