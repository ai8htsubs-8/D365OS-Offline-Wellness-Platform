# Planning Engine

The D365OS Planning Engine turns local Knowledge Engine definitions into a deterministic daily execution plan. It is offline-first and rule-template driven. It does not use AI, cloud services, dashboards, reports, notifications, Health Connect, smartwatch APIs, or UI screens.

## Pipeline

```text
KnowledgeRepository
  -> JourneyState
  -> PhaseEngine
  -> MissionGenerator
  -> RoutineGenerator
  -> TaskGenerator
  -> PlanningRuleEngine
  -> ExecutionPlan
```

## Components

- `JourneyStateService` reads `journey_start_date` from app settings and calculates the active day, phase, progress, remaining days, and journey status.
- `PhaseEngine` resolves the active phase, phase priorities, recommended routines, focus areas, and scoring profile from the Knowledge Engine.
- `MissionGenerator` selects a deterministic mission template for the day based on phase, cadence, completion context, and streak context.
- `RoutineGenerator` selects routine instances for morning, office, evening, weekend, or recovery needs.
- `TaskGenerator` expands routine and mission task templates into persisted `ritual_tasks` rows and reuses existing daily tasks to prevent duplicates.
- `PlanningRuleEngine` executes approved local rule-template logic and returns recommendations, warnings, priority order, and recovery suggestions.
- `ExecutionPlanService` persists mission instances, routine instances, and execution plans.
- `DailyPlanningCoordinator` owns the end-to-end orchestration.

## Persistence

Schema version 2 adds planning persistence tables:

- `mission_instances`: one generated mission per local date.
- `routine_instances`: routine selections per local date, unique by date and routine identifier.
- `execution_plans`: one assembled execution plan per local date, including task ids, scoring categories, recommendation ids, warnings, and recovery suggestions.

Generated executable tasks are stored in the existing `ritual_tasks` table. The generator first checks for existing tasks on the local date and returns them unchanged when present.

## Providers

Riverpod wiring lives in `core/config/dependency_providers.dart`:

- `journeyStateServiceProvider`
- `phaseEngineProvider`
- `missionGeneratorProvider`
- `routineGeneratorProvider`
- `planningTaskGeneratorProvider`
- `planningRuleEngineProvider`
- `executionPlanServiceProvider`
- `planningCoordinatorProvider`
- `planningProvider`
- `executionServiceProvider`
- `journeySummaryServiceProvider`
- `journeyProvider`
- `missionProvider`
- `routineProvider`
- `executionPlanProvider`

## Boundary

The Planning Engine creates local execution data only. Screens, charts, analytics, notification scheduling, report rendering, trackers, wearable sync, and AI logic remain separate milestones.

## Verification

Focused checks:

```powershell
flutter test test\core\planning_engine_test.dart
```

Full checks:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```
