# Discipline Engine

Milestone 8 adds the deterministic Discipline Engine for D365OS. Milestone 11 extends its inputs with Nutrition completion through HealthSummary. It evaluates the current day locally by combining Planning Engine output, Health Engine summary data, and today's ritual task execution state.

The Discipline Engine is not AI. It does not call the internet, cloud services, analytics, notifications, charts, reports, Health Connect, or smartwatch APIs.

## Lifecycle

```text
Planning Engine
  -> Health Engine
  -> Discipline Engine
  -> Execution Dashboard
```

Runtime flow:

```text
PlanningService.ensureTodayPlan
  -> HealthEngineService.loadSummary
  -> RitualTaskRepository.getByDate
  -> DisciplineEngineService.generateSnapshot
  -> DisciplineSnapshotRepository.save
  -> Dashboard state
```

Health and Nutrition changes increment a local health change token through their controllers. Discipline providers watch that token and reload the current snapshot when water, sleep, steps, smoking, measurements, vitals, or nutrition logs change.

## Module Layout

`lib/core/discipline` owns the milestone:

- `models/discipline_snapshot.dart`: immutable `DisciplineSnapshot` and `DisciplineConsistency`.
- `calculators/discipline_score_calculator.dart`: score weights, component scoring, and consistency/streak calculations.
- `repositories/discipline_snapshot_repository.dart`: SQLite persistence for snapshot history.
- `services/discipline_engine_service.dart`: orchestration between Planning, Health, tasks, and persistence.
- `providers/discipline_providers.dart`: Riverpod providers for service, snapshot, and dashboard consumption.
- `validation/discipline_snapshot_validator.dart`: score/date validation before persistence.
- `discipline.dart`: public barrel export.

## Snapshot Fields

A `DisciplineSnapshot` stores:

- `date`
- `overallScore`
- `movementScore`
- `hydrationScore`
- `sleepScore`
- `nutritionScore`
- `appearanceScore`
- `smokingScore`
- `routineScore`
- `missionScore`
- `completionScore`
- `consistencyScore`
- `warnings`
- `recommendations`
- `nextPriority`
- `todaySuccess`
- `sevenDaySuccessRate`
- `thirtyDaySuccessRate`
- `currentStreak`
- `longestStreak`

Scores are stored on a 0 to 100 scale.

## Score Calculation

Default weights are centralized in `DisciplineScoreWeights.defaults`:

- Movement: 16%
- Hydration: 14%
- Sleep: 14%
- Nutrition: 10%
- Appearance: 8%
- Smoking: 10%
- Routine: 12%
- Mission: 8%
- Completion: 6%
- Consistency: 2%

Movement, hydration, and sleep use Health Engine completion percentages. Smoking uses the Health Engine reduction signal. Nutrition uses the larger of HealthSummary nutrition completion and matching nutrition ritual task completion. Appearance currently uses matching ritual task completion. Routine, mission, and completion use today's ritual task status.

## Consistency Calculation

The engine calculates:

- Today success: overall score >= 70.
- 7-day success rate: successful logged days in the current 7-day window.
- 30-day success rate: successful logged days in the current 30-day window.
- Current streak: consecutive successful days ending today.
- Longest streak: longest successful consecutive run in persisted history.

## Priority Engine

`nextPriority` is deterministic and produced by the service, not widgets. Current ordering favors urgent recovery and execution gaps:

1. Drink water when hydration is below 30%.
2. Finish walk when movement has started but is incomplete.
3. Start movement when no movement is logged.
4. Log sleep when no sleep is recorded.
5. Log smoking honestly if not tracked.
6. Complete the highest-priority pending ritual task.
7. Record measurements when no measurement is available.
8. Maintain discipline when the day is already stable.

## Warning Engine

Warnings are deterministic examples such as:

- `No health data entered.`
- `Hydration below 30%.`
- `No sleep recorded.`
- `Smoking higher than yesterday.`
- `No movement logged.`

## Recommendation Engine

Recommendations are deterministic text, for example:

- `You are close to today's target.`
- `Walking for another 20 minutes will complete today's movement goal.`
- `Logging sleep will complete your recovery record.`
- `Drink X ml to complete hydration.`

## Persistence

Migration V3 creates `discipline_snapshots` with one row per local date. The repository upserts snapshots by date and supports date-range history reads for consistency calculations.

## Dashboard Integration

The execution dashboard now displays:

- Overall discipline
- Movement
- Hydration
- Sleep
- Smoking
- Mission
- Current priority
- Warnings
- Recommendations

Dashboard widgets consume `ExecutionDashboardState`. They do not call Discipline, Health, Planning, or SQLite repositories directly.

## Future AI Integration

Future local-first AI can consume `DisciplineSnapshot` as a decision context after explicit approval. The current milestone intentionally stops at deterministic local logic.
