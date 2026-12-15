# Architecture

D365OS uses an Android-first, offline-first Flutter architecture. The current core platform includes the local SQLite foundation, Knowledge Engine, Planning Engine, execution UI, Health Engine, deterministic Discipline Engine, local Exercise Engine, offline Nutrition Engine, deterministic Transformation Engine, offline Appearance Engine, offline Recovery Engine, deterministic Insights Engine, Data Integrity Engine, Release Strategy, Visualization Engine foundation, bounded local Reporting Engine, bounded local Notification Engine, and optional Android Health Connect Integration Engine. It does not implement direct wearable-vendor APIs, cloud, export, remote push, predictive analytics, OCR, barcode scanning, image analysis, or AI coach engines.

## Application Bootstrap

`main.dart` performs binding initialization, creates an `AppBootstrap`, and runs the root app inside an `UncontrolledProviderScope` backed by a configured `ProviderContainer`.

`AppBootstrap` is responsible for:

- Selecting the `AppEnvironment`.
- Creating local log storage.
- Creating Riverpod provider overrides.
- Logging startup locally.
- Reconciling previously enabled local notifications without prompting.
- Reconciling previously enabled Health Connect import without prompting.
- Returning a typed `Result<AppBootstrapResult>`.

Notification and Health Connect reconciliation failures are logged and do not remove local data or fail application bootstrap.

## Dependency Injection

Dependency registration lives in `core/config/dependency_providers.dart`. Riverpod providers own service construction and allow test overrides. Mutable app state belongs inside provider-owned objects such as `ThemeManager` and `SessionManager`, not static globals.

Primary dependency flow:

```text
main.dart
  -> AppBootstrap
  -> ProviderContainer
  -> D365OSApp
  -> AppTheme + GoRouter + platform services
```

## Theme System

`core/theme` defines:

- `ThemeManager`
- `AppTheme.light`
- `AppTheme.dark`
- `AppTypography`
- `AppSpacing`
- `AppRadius`
- `AppElevation`
- `AppColors`
- `AppIconSizes`
- `AppDurations`

The theme system now supports the first dark-first execution UI and remains the source for spacing, radius, typography, and Material 3 styling. The production Home additionally consumes semantic Spatial Glass depth, material, contrast, blur, and reduced-transparency tokens from `core/theme/spatial_glass_theme.dart`.

## Routing

`core/router` declares the complete platform route map using GoRouter. The authenticated shell hosts exactly five primary destinationsâ€”Home, Plan, Health, Progress, and More. More and contextual shortcuts open approved authenticated secondary routes; unapproved feature routes remain guarded scaffolds.

## Security Foundation

`core/security` provides:

- `SecurityManager`
- `PinManager`
- `PinHasher`
- `BiometricManager`
- `SessionManager`
- `AutoLockManager`
- `SecureStorageService`
- `AuthenticationState`
- `AuthenticationRepository`

PIN hashing uses salted HMAC-SHA256. Secure storage is behind an injectable backend. Biometric access is behind an injectable client. No authentication screens are implemented.

## Database Foundation

`core/database` provides:

- `DatabaseService`
- `DatabaseManager`
- `MigrationManager`
- `DatabaseInitializer`
- `BaseRepository`
- `Repository`
- `DatabaseException`
- `DatabaseResult`

SQLite schema version 9 is created through `MigrationV1` through `MigrationV9`, with table/index creation isolated under `core/database/schema`. Migration V5 adds Transformation snapshots, V6 Appearance persistence, V7 Recovery persistence, V8 Insights snapshots, and V9 normalized Health Connect records plus sync runs. Milestones 16 through 19 reuse existing tables or add documentation/display behavior. Future migrations must remain versioned and tested.

## Rule Engine Foundation

`core/rules` defines the reusable D365OS rule engine:

- `RuleEngine`
- `Rule`
- `RuleResult`
- `RulePriority`
- `RuleCategory`
- `RuleContext`
- `Recommendation`
- `RecommendationType`
- `RecommendationPriority`
- `DailyPlanGenerator`
- `RuleRepository`

The engine sorts rules by priority and aggregates recommendations. Advanced business rules remain outside the approved scope unless implemented by an approved engine such as Nutrition.

## Notification Engine

`core/notifications` owns opt-in local-only Android reminder scheduling:

- `NotificationService`
- `Reminder`
- `ReminderCategory`
- `ReminderPriority`
- `ReminderPolicy`
- `ReminderScheduler`
- `ReminderRepository`
- `NotificationPermissionManager`
- `NotificationScheduleEngine`
- `NotificationEngineService`
- `NotificationPreferencesStore`
- `DatabaseNotificationDataSource`

The engine generates at most seven local calendar days of approved reminders, uses stable IDs for Android replacement and SQLite upsert, cancels stale schedules, defaults to generic lock-screen text, adjusts reminders around configurable quiet hours, and requests permission only from explicit user intent. It uses the existing V1 `reminders` table and inexact scheduling, so Milestone 19 adds no migration or exact-alarm permission. Remote push, cloud, wearables, Health Connect, analytics, and AI are excluded.

## Health Abstraction

`core/health` defines provider contracts for manual, Health Connect, and future direct wearable sources. The Health Connect provider delegates to the Milestone 20 sync service; the direct wearable provider remains unavailable.

`core/health_connect` owns read-only Android availability, permission, bounded import, stable deduplication, source resolution, sync status, and SQLite persistence. `core/health_engine` combines resolved imports with manual data while preserving manual-entry priority and keeping UI code away from direct database calls.

## Discipline Engine

`core/discipline` evaluates the day after Planning and Health data are available. `DisciplineEngineService` reads `ExecutionPlan`, `HealthSummary`, today ritual tasks, journey state, and mission context, then generates and persists a deterministic `DisciplineSnapshot`. The engine owns score weights, consistency/streak calculation, next-priority selection, warnings, and recommendations. It is the future decision context for approved AI work, but it is not AI.

## Exercise Engine

`core/exercise` generates today's workout from local Planning context, reusable exercise definitions, and deterministic workout plan templates. `WorkoutEngineService` creates, starts, finishes, and persists sessions through `WorkoutSessionRepository`, marks matching fitness/movement tasks complete, writes manual movement/calorie output through Health Engine, and lets Discipline Engine reflect completion through existing task and health state. It is local-only and does not use AI, Health Connect, smartwatch APIs, notifications, reports, charts, or cloud services.

## Nutrition Engine

`core/nutrition` determines whether today's food intake supports the mission, workout, recovery, and transformation goals. `NutritionEngineService` reads local food knowledge, settings, Planning context, workout completion, and `nutrition_logs`, then returns `NutritionSummary`, meal templates, warnings, and recommendations. It is deterministic and local-only, with no charts, reports, OCR, barcode scanning, cloud, analytics, or AI.

## Transformation Engine

`core/transformation` is the authoritative daily cross-engine state. `TransformationEngineService` reads Planning and Journey state, `DisciplineSnapshot`, `HealthSummary`, `NutritionSummary`, workout sessions, optional `AppearanceSnapshot`, and optional `RecoverySnapshot`, then generates and persists `TransformationSnapshot` rows. It calculates overall transformation score, adherence, readiness, weekly momentum, risk level, next best action, and Appearance contribution without reports, charts, AI, cloud, Health Connect, smartwatch behavior, or Recovery Engine detail screens.

## Appearance Engine

`core/appearance` owns visible transformation routines, 1-guard buzz cut scheduling, beard/scalp/skin care, metadata-only progress photos, deterministic Appearance scoring, warnings, recommendations, validation, repositories, and providers. It stores local routine logs and snapshots through Migration V6 and reuses `progress_photos` for local file path metadata only. It does not analyze images, sync photos, diagnose medical conditions, or build reports/charts.

## Recovery Engine

`core/recovery` determines whether today's body state supports today's execution plan. `RecoveryEngineService` reads Planning, Health, Exercise, Nutrition, Appearance, task execution, and recent Recovery history, then persists one `RecoverySnapshot` per local date. It calculates Recovery score, readiness, risk, consistency, momentum, trend, status, factors, warnings, recommendations, and next recovery action. Recovery gives Planning read-only workout-intensity guidance without regenerating plans, contributes `recoveryScore` to Discipline, and feeds score, readiness influence, warnings, and recommendations into Transformation. It does not add charts, reports, notifications, wearable integration, Health Connect, cloud, analytics, history UI, or AI.

## Insights Engine

`core/insights` is the deterministic analysis layer after Transformation. `InsightsEngineService` reads historical and current approved engine outputs, detects local patterns, calculates 7-day and 30-day trend direction, builds template summaries, warnings, and recommendations, and persists one `InsightSnapshot` per local date. It is read-only toward upstream engines and writes only `insight_snapshots`. It does not regenerate plans, mutate engine snapshots, build charts or reports, call cloud services, run predictive analytics, use machine learning, or generate AI text.

## Data Integrity Engine

`core/data_integrity` is the deterministic review and correction layer after Insights. `DataIntegrityService` reviews approved existing tables, validates corrections, edits rows, deletes rows, restores soft-deleted rows where supported, writes audit records to `audit_logs`, detects integrity issues, and invalidates only affected Health, Recovery, Discipline, Transformation, and Insights providers. It does not create reports, charts, analytics, cloud sync, Health Connect, smartwatch behavior, notification content, machine learning, or AI.


## Visualization Engine

`core/visualization` is the display-only foundation after Data Integrity. `VisualizationEngineService` consumes existing Transformation, Recovery, Discipline, Health, and Insights outputs and converts them into immutable visualization models for dashboards and future approved readers. It may clamp percentages and map display severity, but it does not duplicate engine scoring formulas, query SQLite, write repositories, build full reports, export PDF/CSV, add chart packages, or call cloud/AI services.

## Reporting Engine

`core/reporting` is a bounded read-only consumer of existing Transformation, Recovery, Discipline, and Insights snapshots. `ReportingEngineService` produces 7-day and 30-day display averages, first-to-latest recorded trends, and recent insight timeline items using Visualization models. `ReportingRepository` stores only regenerable summaries in the existing `reports` table, upserts identical periods, and retains the latest 24 reports per period. The authenticated `/reports` route is opened from Progress. Reporting does not mutate upstream engines, add scoring formulas, export data, use external chart packages, call cloud services, or run predictive analytics or AI.

## Backup Foundation

`core/backup` defines backup metadata and backup, restore, export, import, and repository contracts. No export/import implementation is included.

## Error Handling

`core/exceptions` provides typed failures and `Result<T>` so services can return explicit success or failure without throwing across architectural boundaries.

## Offline-First Policy

D365OS remains local-first:

- No cloud.
- No Firebase.
- No analytics.
- No ads.
- No subscriptions.
- No accounts.
- No runtime internet dependency.



## Knowledge Engine Foundation

`core/knowledge` is the source-of-truth layer for D365OS domain definitions. Feature modules must not hardcode routines, habits, tasks, workouts, grooming schedules, scoring weights, recommendations, or phase ranges.

Primary flow:

```text
HabitDefinition
  -> RoutineDefinition / PhaseDefinition / MissionTemplate
  -> TaskTemplateGenerator
  -> TaskTemplate output for future daily task creation
```

The Knowledge Engine is local and deterministic. It is not AI and does not execute rules. It provides structured definitions, validation, read-only repository access, and reusable generation templates for future milestones.

Key packages:

- `core/knowledge/models`: immutable definition models with map/json conversion and validation.
- `core/knowledge/definitions`: the assembled default library.
- `core/knowledge/habits`, `routines`, `phases`, `templates`, `recommendations`, `scoring`: domain definition sets.
- `core/knowledge/generator`: template generation from definitions.
- `core/knowledge/repositories`: read-only loading and lookup APIs.
- `core/knowledge/services`: validated service facade for future modules.
- `core/knowledge/validation`: duplicate, range, and reference validation.

Future Rule Engine integration should consume `RuleTemplate` and `RecommendationTemplate` definitions from this layer, then execute approved rules in a separate milestone.
## Planning and Execution Engine

`core/planning` consumes Knowledge Engine definitions and turns them into a persisted daily execution plan.

Primary flow:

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

The Planning Engine persists mission instances, routine instances, execution plans, and generated `ritual_tasks`. It is deterministic, local-only, and rule-template based. It does not build UI, dashboards, notifications, trackers, reports, smartwatch integration, Health Connect integration, analytics, or AI behavior.
## Execution UI

`features/dashboard` owns the approved user experience. `ApplicationShellPage` uses a state-preserving bottom navigation shell with Home, Plan, Health, Progress, and More. Workout, Nutrition, Appearance, Recovery, Reports, Review, Notifications, Settings, Future, Health Connect Status, and About are secondary authenticated destinations reached from More or contextual shortcuts.

The UI consumes `ExecutionDashboardController`, which reads the Planning Engine through Riverpod providers and persists task status changes through `RitualTaskRepository`. Widgets do not query SQLite directly.

Home renders only the mission, next action, compact progress, and critical tasks by default; Plan owns journey, routine, full task, and execution detail. Health groups existing provider output by domain. Progress composes existing Transformation, Discipline, Recovery, Insights, Reporting, and Visualization outputs without new calculation. Settings and Review organize existing controls and records into scannable groups. Widgets do not query SQLite directly, and Milestone 20.5 adds no engine or persistence behavior.
## Milestone 21
The local profile aggregate (schema V10) is the personalization boundary for existing engines.
