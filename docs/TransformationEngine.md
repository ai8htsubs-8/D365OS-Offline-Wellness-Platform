# Transformation Engine

Status: Implemented
Milestone: 12
Date: 2026-07-06

## Purpose

The Transformation Engine is the deterministic local layer that combines approved engine outputs into one daily transformation state.

It consumes:

- `DisciplineSnapshot`
- `HealthSummary`
- `WorkoutSession` and `WorkoutSummary`
- `NutritionSummary`
- `ExecutionPlan`
- `JourneyState`

It produces and persists one `TransformationSnapshot` per local date.

## Boundary

The engine is not reports, charts, analytics, AI coaching, cloud sync, Health Connect, smartwatch behavior, notifications, Appearance Engine, or Recovery Engine detail screens.

It is local-only and deterministic. It uses existing engine outputs and does not invent personal data.

## Package

The engine lives under `lib/core/transformation/`:

- `models/`: immutable snapshot, score, signal, recommendation, risk, momentum, readiness, trend, and next-action models.
- `calculators/`: deterministic component, readiness, momentum, risk, and next-action calculations.
- `validation/`: snapshot date and score validation.
- `repositories/`: SQLite persistence for daily snapshots.
- `services/`: cross-engine orchestration through `TransformationEngineService`.
- `providers/`: Riverpod service and dashboard providers.

## Snapshot

`TransformationSnapshot` stores:

- date
- overall transformation score
- discipline score
- health score
- exercise score
- nutrition score
- recovery score
- appearance score placeholder from Discipline appearance scoring
- adherence score
- momentum score
- readiness score
- risk level
- next best action
- warnings
- recommendations
- created and updated timestamps

## Scoring

The overall score is a weighted deterministic blend of:

- Discipline score
- Health completion score
- Exercise completion score
- Nutrition score
- Recovery score
- Adherence score
- Weekly momentum

Readiness uses recovery, health, consistency, and adherence. Momentum compares the current score with persisted recent transformation history. Risk is derived from readiness, overall score, and warning count. Next best action prioritizes hydration, sleep, nutrition, exercise, then Discipline Engine priority.

## Persistence

Migration V5 creates `transformation_snapshots` with a unique `snapshot_date`. The table indexes:

- `idx_transformation_snapshots_date`
- `idx_transformation_snapshots_overall_score`
- `idx_transformation_snapshots_risk_level`

The repository owns SQLite mechanics. Widgets and controllers do not query this table directly.

## Providers

The public provider surface is:

- `transformationEngineProvider`
- `transformationSnapshotProvider`
- `transformationDashboardProvider`

The dashboard controller consumes `TransformationEngineService` and exposes the snapshot through `ProgressDashboardSummary`.

## UI Integration

Only the Progress page is updated. It shows:

- Transformation score
- Readiness
- Momentum
- Adherence
- Risk level
- Next best action
- Top recommendations
- Warnings

No charts, reports, analytics pages, or new detail screens are added.

## Tests

Coverage includes:

- Migration V5 table and indexes
- Snapshot generation
- Overall score composition
- Adherence, readiness, momentum, risk, and next-action behavior
- Persistence and reload by date
- Refresh after health, nutrition, and workout changes
- Dashboard Progress state
- Progress page labels
