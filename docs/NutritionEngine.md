# Nutrition Engine

Status: Implemented
Milestone: 11
Date: 2026-07-06

## Purpose

The Nutrition Engine determines whether today's nutrition supports today's mission, workout, recovery, and long-term transformation goals. It is not a calorie tracker and it does not provide medical, cloud, barcode, OCR, charting, reporting, notification, smartwatch, Health Connect, or AI behavior.

## Architecture

The engine lives under `lib/core/nutrition` and follows the repository governance dependency direction:

```text
Knowledge Engine
  -> Planning Engine
  -> Exercise Engine
  -> Nutrition Engine
  -> Health Engine
  -> Discipline Engine
  -> Execution Dashboard
```

Nutrition is local-only. Food entries persist through the existing `nutrition_logs` SQLite table via `NutritionLogRepository` and `NutritionEngineRepository`. Configurable targets are read from `app_settings`.

## Knowledge-Driven Nutrition

Food definitions and meal templates are structured local knowledge. `NutritionFoodKnowledgeBase` includes Andhra-style foods, South Indian foods, common Indian foods, healthy snacks, proteins, vegetables, fruits, healthy fats, complex carbohydrates, beverages, supplements, and recovery foods.

The Knowledge Engine owns the no-curd policy in `core/knowledge/nutrition/nutrition_food_policy.dart`. The app must never recommend `Curd`, `Yogurt`, or `Yoghurt`. Nutrition validation and recommendation generation consume that policy and return safe alternatives such as paneer, milk, sprouts, protein shake, and boiled vegetables.

## Models

Nutrition models are immutable and include:

- `FoodDefinition`
- `MealDefinition`
- `MealTemplate`
- `MealInstance`
- `MealLog`
- `NutritionSummary`
- `NutritionTarget`
- `NutritionRecommendation`
- `NutritionWarning`
- `HydrationRecommendation`
- `MacroSummary`
- `FoodCategory`

## Logging

Manual logging supports Breakfast, Lunch, Dinner, Snack, Tea, and Custom. Quick logging supports the approved food list, quantity scaling, validation, and duplicate immediate-entry protection.

## Targets

Targets are configurable through local settings:

- Calories
- Protein
- Carbs
- Fat
- Meals
- Water

Completed workout sessions raise the protein, calories, carbohydrates, and water target for that day.

## Integration Points

- Planning: `NutritionEngineService.todayMealTemplate` requests the daily plan and selects a meal template from mission, phase, journey, and warning context.
- Exercise: completed workout sessions adjust Nutrition targets and add post-workout recommendations.
- Health: `HealthEngineService` reads `nutrition_logs` and exposes nutrition calories, protein, carbs, fat, and completion on `HealthSummary`.
- Discipline: `DisciplineEngineService` uses Health nutrition completion and nutrition task completion when generating `DisciplineSnapshot`.
- Dashboard: `NutritionPage` consumes Nutrition providers only. Widgets never query SQLite.

## Validation

`NutritionValidator` rejects negative values, invalid quantities, banned foods, impossible macros, implausible single-entry ranges, empty names, and empty quantity units.

## Boundaries

Nutrition Engine does not implement notifications, charts, reports, smartwatch integration, Health Connect, barcode scanning, OCR, cloud sync, analytics, or AI Coach behavior.
