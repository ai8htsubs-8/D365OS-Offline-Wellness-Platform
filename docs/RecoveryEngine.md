# Recovery Engine

Status: Implemented
Milestone: 14
Date: 2026-07-08

## Purpose

The Recovery Engine determines whether today's body state supports today's execution plan. It is deterministic, offline-only, and local to the device.

Recovery is not only sleep. It combines Health, Exercise, Nutrition, Appearance, Planning, and task execution signals into one daily `RecoverySnapshot`.

## Boundary

Recovery does not implement charts, reports, notifications, wearable integration, Health Connect, cloud sync, AI coaching, analytics, or recovery history UI.

The Recovery page is a current-day operational surface only.

## Package

The engine lives under `lib/core/recovery/`:

- `models/`: immutable snapshot, score, readiness, factor, target, history, trend, status, warning, and recommendation models.
- `knowledge/`: deterministic factor targets and weights.
- `calculators/`: score, readiness, risk, consistency, momentum, status, and trend calculations.
- `validators/`: date, score, status, snapshot, and factor-weight validation.
- `recommendations/`: deterministic warning, recommendation, and next-action generation.
- `repositories/`: SQLite persistence for daily recovery snapshots.
- `services/`: Recovery Engine orchestration and refresh entry points.
- `providers/`: Riverpod service, snapshot, and dashboard providers.

## Inputs

Recovery reads:

- `ExecutionPlan` and `JourneyState`
- Today's `HealthSummary`
- Today's `NutritionSummary`
- Today's workout sessions
- Today's ritual tasks
- Optional `AppearanceSnapshot`
- Recent persisted `RecoverySnapshot` history

## Factors

Recovery score combines:

- Sleep completion
- Hydration completion
- Workout completion
- Workout intensity fit
- Nutrition completion
- Smoking behaviour
- Current streak
- Discipline execution from task completion
- Recovery routines
- Appearance recovery routines

Factor weights are centralized in `RecoveryKnowledgeBase.targets` and validated to sum to 1.0.

## Outputs

`RecoverySnapshot` stores:

- Recovery score
- Recovery readiness
- Recovery risk
- Recovery consistency
- Recovery momentum
- Recovery trend
- Recovery status and category
- Recovery factors
- Warnings
- Recommendations
- Next recovery action

## Persistence

Migration V7 creates `recovery_snapshots` with one row per local date. Indexes:

- `idx_recovery_snapshots_date`
- `idx_recovery_snapshots_score`
- `idx_recovery_snapshots_status`

Migration V7 also adds `recovery_score` to `discipline_snapshots` so Recovery can contribute to Discipline without introducing a service cycle.

## Integrations

Planning integration is read-only guidance. Recovery can recommend downgrading workout intensity without regenerating the plan.

Discipline integration consumes `RecoverySnapshot.score.overall` as `DisciplineSnapshot.recoveryScore`.

Transformation integration consumes Recovery score, readiness influence, warnings, and recommendations.

Health, workout, nutrition, smoking, and appearance changes refresh Recovery through explicit service methods and provider invalidation.

## UI

The Recovery tab renders:

- Recovery Score
- Readiness
- Recovery Factors
- Warnings
- Recommendations
- Recovery Trend as text
- Next Recovery Action

No charts or history UI are included.

## Tests

Coverage includes:

- Migration V7 table and indexes
- Recovery scoring and persistence
- Readiness, warning, recommendation, and next-action behavior
- Refresh after Health, workout, nutrition, smoking, and Appearance changes
- Planning guidance without plan regeneration
- Discipline integration
- Transformation integration
- Recovery tab rendering