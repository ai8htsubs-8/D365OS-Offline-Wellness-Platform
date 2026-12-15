# Exercise Engine

Milestone 9 adds the local Exercise Engine for D365OS. It generates the daily workout, persists workout sessions, records exercise completion, updates matching planning tasks, contributes movement/calorie data to the manual Health Engine, and lets the Discipline Engine reflect workout completion through task and health state.

## Scope

The engine is deterministic, offline-only, and local-first.

It does not use AI, Health Connect, smartwatch APIs, cloud sync, charts, reports, notifications, nutrition logic, or internet services.

## Core Package

`lib/core/exercise` contains:

- `models`: immutable exercise, workout plan, session, record, summary, recommendation, body-part, and recovery types.
- `templates`: reusable exercise definitions and plan templates for Beginner, Fat Loss, Muscle Gain, Maintenance, Recovery, Office Day, and Travel Day.
- `calculators`: duration, calorie, step, and distance estimates.
- `validation`: plan and session state-transition checks.
- `repositories`: SQLite persistence for workout plans, sessions, and exercise records.
- `services`: `WorkoutEngineService` for generation and session lifecycle orchestration.
- `providers`: Riverpod providers and page controller.

## Exercise Library

The library includes Walking, Jogging, Cycling, Pushups, Squats, Lunges, Plank, Dead Bug, Glute Bridge, Shoulder Press, Bench Press, Incline Press, Chest Fly, Rows, Lat Pulldown, Pullups, Bicep Curl, Hammer Curl, Tricep Pushdown, Overhead Extension, Face Pull, Lateral Raise, Leg Press, Leg Curl, Leg Extension, Calf Raise, Russian Twist, Mountain Climber, Burpees, Stretching, and Mobility.

Body-part categories are Chest, Back, Shoulders, Arms, Legs, Core, Cardio, Mobility, and Recovery.

## Engine Flow

```text
Knowledge / Planning context
  -> WorkoutEngineService.generateTodaysWorkout
  -> WorkoutPlan template
  -> RitualTask fitness routine entry
  -> WorkoutSession lifecycle
  -> HealthEngineService movement entry
  -> DisciplineSnapshot recalculation through task and health state
```

## Database

`MigrationV4` adds `workout_plans` and enriches existing `workout_sessions` and `workout_exercises` with plan identifiers, session timing, recovery status, summary JSON, exercise identifiers, body parts, set indexes, and completion flags.

## UI

`WorkoutPage` is available as a shell tab. It shows today's workout, grouped exercises, sets, reps, estimated duration, recovery status, today's session history, and a completion action that persists the session and updates Health/Discipline inputs.

## Tests

Run:

```powershell
flutter test test\core\exercise_engine_test.dart
```
