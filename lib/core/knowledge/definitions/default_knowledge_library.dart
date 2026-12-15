import '../grooming/grooming_templates.dart';
import '../habits/habit_definitions.dart';
import '../hydration/hydration_templates.dart';
import '../models/knowledge_models.dart';
import '../nutrition/meal_templates.dart';
import '../phases/phase_definitions.dart';
import '../recommendations/recommendation_templates.dart';
import '../routines/routine_definitions.dart';
import '../scalp/scalp_care_templates.dart';
import '../scoring/scoring_definitions.dart';
import '../sleep/sleep_templates.dart';
import '../smoking/smoking_templates.dart';
import '../templates/mission_templates.dart';
import '../templates/rule_templates.dart';
import '../templates/task_templates.dart';
import '../workouts/workout_templates.dart';
import 'achievement_definitions.dart';

KnowledgeLibrary defaultKnowledgeLibrary() {
  return KnowledgeLibrary(
    phases: phaseDefinitions,
    habits: habitDefinitions,
    routines: routineDefinitions,
    missions: missionTemplates,
    rules: ruleTemplates,
    taskTemplates: taskTemplates,
    recommendations: recommendationTemplates,
    scoring: scoringDefinitions,
    workouts: workoutTemplates,
    meals: mealTemplates,
    hydration: hydrationTemplates,
    sleep: sleepTemplates,
    smoking: smokingTemplates,
    grooming: groomingTemplates,
    scalpCare: scalpCareTemplates,
    achievements: achievementDefinitions,
  );
}
