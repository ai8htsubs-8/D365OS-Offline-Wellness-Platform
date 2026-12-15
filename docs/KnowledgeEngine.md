# Knowledge Engine

The D365OS Knowledge Engine is a local, deterministic source of truth for reusable domain definitions.

It is not an AI system. It does not execute business rules. It does not create UI. It prepares the structured foundation future modules will consume.

## Purpose

Feature modules should not hardcode routines, habits, tasks, workouts, grooming schedules, recommendations, scoring weights, or phase ranges. They should consume definitions from `core/knowledge`.

## Definition Flow

```text
HabitDefinition
  -> RoutineDefinition
  -> PhaseDefinition
  -> MissionTemplate
  -> TaskTemplateGenerator
  -> TaskTemplate
```

## Components

- `models`: immutable typed models with `copyWith`, `fromMap`, `toMap`, `fromJson`, `toJson`, equality, and validation.
- `definitions`: assembled default local library.
- `habits`: reusable habits such as Morning Water, Workout, Sleep Target, Smoking Log, and Journal.
- `routines`: Morning, Office, Evening, Weekend, and Recovery routines.
- `phases`: five 365-day transformation phases.
- `templates`: mission, rule, and task templates.
- `recommendations`: reusable recommendation copy and metadata.
- `scoring`: configurable score categories and weights.
- `generator`: template-only task generation.
- `repositories`: read-only lookup access.
- `services`: validated facade for future modules.
- `validation`: duplicate, phase-range, and cross-reference checks.

## Future Integration

Milestone 5B consumes this foundation through the Planning Engine to create daily missions, routines, task templates, recommendations, and scoring profile selection. Dashboards, trackers, notifications, reports, Health Connect, smartwatch sync, analytics, and AI remain outside this layer.
