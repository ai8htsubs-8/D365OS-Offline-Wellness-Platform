# Developer Guide

## Environment

- Flutter Stable.
- Dart SDK supplied by Flutter.
- Android-first local development.
- Android API 26 or newer; the Health Connect client does not support the previous API 24 floor.
- Run the commands from the repository root.

## Setup

```powershell
flutter pub get
```

## Quality Checks

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

## Database Development

The SQLite foundation lives under `lib/core/database`.

Key files:

- `d365_database.dart` opens the configured SQLite database.
- `schema/database_schema.dart` declares schema version, required tables, required indexes, and foreign key configuration.
- `schema/migration_v1.dart` creates foundational tables including `nutrition_logs`.
- `schema/migration_v4.dart` adds Exercise Engine workout plan/session/record support.
- `schema/migration_v5.dart` adds Transformation Engine snapshot persistence.
- `schema/migration_v6.dart` adds Appearance Engine routine logs and snapshot persistence.
- `schema/migration_v7.dart` adds Recovery Engine snapshot persistence and Discipline recovery score storage.
- `schema/migration_v8.dart` adds Insights Engine snapshot persistence.
- `schema/migration_v9.dart` adds Health Connect normalized-record and sync-run persistence.
- `seed/database_seeder.dart` seeds default settings, achievement definitions, and optional 365-day plan rows.
- `models/` contains table models.
- `repositories/` contains repository contracts and SQLite implementations.
- `validation/database_validation.dart` contains database validation helpers.

Database tests use `sqflite_common_ffi`, so they do not require an Android emulator:

```powershell
flutter test test\core\database_foundation_test.dart
```

Do not seed fake personal data. Do not automatically seed 365 daily plan rows on app launch. Call the seeder explicitly from a future approved onboarding/setup flow.

## Platform Development Rules

- Keep reusable services under `lib/core`.
- Keep feature folders empty until their milestones are approved, except for active dashboard shell pages.
- Use Riverpod providers from core modules for dependency assembly.
- Use `Result<T>` for recoverable service outcomes where established.
- Use typed failures from `core/exceptions/failure.dart`.
- Keep plugin APIs behind injectable managers or services.
- Do not add cloud services, Firebase, analytics, ads, subscriptions, user accounts, or runtime internet dependencies.

## Appearance Engine Development

The Appearance Engine lives under `lib/core/appearance` and is tested by:

```powershell
flutter test test\core\appearance_engine_test.dart
```

Appearance development rules:

- Keep appearance knowledge, templates, scoring, validation, repositories, services, and providers in `core/appearance`.
- Store progress photos as metadata-only local file paths; do not inspect image bytes.
- Keep buzz cut support limited to 1-guard scheduling and scalp care routines.
- Expose Planning tasks without regenerating Planning Engine output.
- Feed deterministic score, warnings, and recommendations to Transformation through explicit service injection.
- Do not add image analysis, face recognition, cloud sync, charts, reports, smartwatch behavior, Health Connect behavior, medical diagnosis, or surgical planning.

## Milestone Boundary

Do not expand Reporting, Notifications, or Health Connect beyond their approved bounded local scopes. Direct wearable/vendor integration, PDF/CSV export, external chart packages, remote push, exact alarms, Health Connect write-back or background/history/route access, OCR, barcode scanning, cloud behavior, predictive analytics, image analysis, medical diagnosis, surgical planning, and AI behavior still require explicit approval.

## Knowledge Engine Development

The Knowledge Engine lives under `lib/core/knowledge` and is tested by:

```powershell
flutter test test\core\knowledge_engine_test.dart
```

Rules for knowledge changes:

- Add reusable definitions instead of hardcoding domain strings in feature modules.
- Keep definitions local, deterministic, and offline.
- Update validators when adding new cross-reference types.
- Keep rule templates declarative; do not add rule execution in the Knowledge Engine.
- Keep Nutrition food policy in Knowledge Engine, not widgets or UI.

## Planning Engine Development

The Planning Engine lives under `lib/core/planning` and is tested by:

```powershell
flutter test test\core\planning_engine_test.dart
```

Planning development rules:

- Consume definitions from `KnowledgeRepository`; do not hardcode phase, routine, mission, habit, recommendation, or scoring data in feature UI.
- Keep generation deterministic and offline.
- Persist mission/routine/execution plan state through planning tables.
- Persist executable daily work through `ritual_tasks`.
- Prevent duplicate daily tasks and duplicate daily execution plans.
- Keep UI, reports, analytics, notifications, wearable sync, Health Connect, and AI outside this layer.

## Execution UI Development

The execution UI lives under `lib/features/dashboard` and is tested by:

```powershell
flutter test test\features\execution_dashboard_controller_test.dart
flutter test test\features\execution_ui_test.dart
flutter test test\features\nutrition_ui_test.dart
flutter test test\features\appearance_ui_test.dart
flutter test test\features\insights_ui_test.dart
```

Execution UI rules:

- Consume providers and controllers; widgets must not query SQLite directly.
- Keep dashboard data sourced from approved core engines.
- Persist task status changes through `ExecutionDashboardController.updateTaskStatus`.
- Keep Workout UI wired through Exercise Engine providers/controllers only.
- Keep Nutrition UI wired through Nutrition Engine providers/controllers only.
- Keep Health UI wired through Health Engine providers/controllers only.
- Keep Appearance UI wired through Appearance Engine providers/controllers only.
- Keep Progress Insights wired through Insights Engine providers only.
- Keep Review wired through Data Integrity providers only.
- Use Visualization widgets for display-ready score, KPI, timeline, and insight surfaces without adding repository access to widgets.
- Keep report UI wired through Reporting providers only. Avoid external charts, exports, notifications, Health Connect, smartwatch, OCR, barcode scanning, cloud, predictive analytics, machine learning, and AI behavior in this layer.

## Health Engine Development

The manual Health Engine lives under `lib/core/health_engine` and is tested by:

```powershell
flutter test test\core\health_engine_test.dart
```

Health development rules:

- Use `HealthEngineService` for summary loading and manual entry persistence.
- Use tracker controller providers from `health_engine_providers.dart` in UI code.
- Do not call SQLite repositories directly from widgets.
- Keep completion and smoking reduction calculations deterministic and local.
- Update `ritual_tasks.actual_value` through the service when matching daily tasks exist.
- Health may read local nutrition logs for summary fields, but Health does not own Nutrition decisions.
- Keep Health Connect, smartwatch sync, charts, reports, notifications, cloud, and AI out until approved.

## Exercise Engine Development

The Exercise Engine lives under `lib/core/exercise` and is tested by:

```powershell
flutter test test\core\exercise_engine_test.dart
```

Exercise development rules:

- Use `WorkoutEngineService` for daily workout generation and session lifecycle changes.
- Keep exercise definitions and workout plan templates deterministic and local.
- Persist workout plans, sessions, and exercise records through `WorkoutSessionRepository`.
- Update planning tasks and Health Engine movement through the service, not from widgets.
- Use Exercise Engine providers in UI code; do not query SQLite directly.
- Exercise may influence Nutrition targets through completed workout sessions, but Exercise does not own food or meal decisions.
- Keep charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, and AI out until approved.

## Nutrition Engine Development

The Nutrition Engine lives under `lib/core/nutrition` and is tested by:

```powershell
flutter test test\core\nutrition_engine_test.dart
flutter test test\features\nutrition_ui_test.dart
flutter test test\features\appearance_ui_test.dart
flutter test test\features\insights_ui_test.dart
```

Nutrition development rules:

- Use `NutritionEngineService` for meal template selection, summary loading, scoring, recommendations, and logging.
- Keep food definitions and meal templates deterministic, local, and structured.
- Keep the no-curd rule in `core/knowledge/nutrition/nutrition_food_policy.dart`; widgets must never own this policy.
- Persist meal entries through `NutritionEngineRepository` and the existing `nutrition_logs` table.
- Use Nutrition Engine providers in UI code; do not query SQLite directly.
- Let completed workout sessions influence targets through the service only.
- Health may summarize nutrition logs, and Discipline may score nutrition completion, but neither owns Nutrition decisions.
- Keep charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, OCR, barcode scanning, and AI out until approved.

## Recovery Engine Development

The Recovery Engine lives under `lib/core/recovery` and is tested by:

```powershell
flutter test test\core\recovery_engine_test.dart
flutter test test\features\recovery_ui_test.dart
```

Recovery development rules:

- Use `RecoveryEngineService` to generate, refresh, calculate, and persist snapshots.
- Keep factor targets and weights centralized in `RecoveryKnowledgeBase.targets`.
- Keep score, readiness, warning, recommendation, and next-action behavior deterministic and local.
- Read Planning, Health, Exercise, Nutrition, Appearance, task state, and Recovery history through services and repositories, not widgets.
- Persist one `recovery_snapshots` row per local date.
- Give Planning read-only intensity guidance without regenerating plans.
- Feed Recovery score to Discipline and Recovery score, readiness influence, warnings, and recommendations to Transformation.
- Use `recoveryDashboardProvider` in UI code; widgets must not query SQLite directly.
- Keep charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, Recovery history UI, and AI out until approved.

## Insights Engine Development

The Insights Engine lives under `lib/core/insights` and is tested by:

```powershell
flutter test test\core\insights_engine_test.dart
flutter test test\features\insights_ui_test.dart
```

Insights development rules:

- Use `InsightsEngineService` to read approved engine outputs, detect patterns, summarize trends, generate warnings and recommendations, and persist Insight snapshots.
- Keep pattern detection deterministic in `InsightPatternDetector`.
- Keep summaries, warnings, and recommendations template-based; do not use LLMs.
- Persist one `insight_snapshots` row per local date.
- Read upstream engine outputs without mutating them, regenerating plans, or refreshing upstream snapshots.
- Use `insightsDashboardProvider` in UI code; widgets must not query SQLite directly.
- Keep charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, predictive analytics, machine learning, and AI out until approved.

## Data Integrity Engine Development

The Data Integrity Engine lives under `lib/core/data_integrity` and is tested by:

```powershell
flutter test test\core\data_integrity_engine_test.dart
flutter test test\features\data_integrity_ui_test.dart
```

Data Integrity development rules:

- Use `DataIntegrityService` for review, correction, delete, undo delete, audit logging, validation, and recalculation orchestration.
- Store correction audit records in the existing `audit_logs` table.
- Keep history reads and edits limited to approved existing manual tables and snapshots.
- Recalculate or invalidate only affected Health, Recovery, Discipline, Transformation, and Insights outputs.
- Use `dataIntegrityProvider`, `historyProvider`, `auditProvider`, and `recalculationProvider` in UI code; widgets must not query SQLite directly.
- Keep reports, charts, notifications, Health Connect, smartwatch sync, cloud, analytics, predictive analytics, machine learning, OCR, barcode scanning, image analysis, and AI out until approved.


## Visualization Engine Development

The Visualization Engine lives under `lib/core/visualization` and is tested by:

```powershell
flutter test test\core\visualization_engine_test.dart test\core\visualization_widgets_test.dart
```

Visualization development rules:

- Use `VisualizationEngineService` to convert existing engine outputs into display-ready models.
- Keep score formulas in the owning engines; Visualization may only clamp display percentages and map display severity.
- Keep widgets presentational and Material 3/dark-theme friendly.
- Do not write SQLite, create reports, add chart packages, export PDF/CSV, schedule notifications, add Health Connect, smartwatch sync, cloud, analytics, machine learning, or AI.

## Reporting Engine Development

The Reporting Engine lives under `lib/core/reporting` and is tested by:

```powershell
flutter test test\core\reporting_engine_test.dart test\features\reporting_ui_test.dart
```

Reporting development rules:

- Read existing Transformation, Recovery, Discipline, and Insights snapshots without mutating or regenerating them.
- Keep report periods bounded to 7 and 30 days unless a later ADR approves another range.
- Treat averages and first-to-latest deltas as display aggregation, never as new authoritative business scores.
- Persist only regenerable summaries in the existing `reports` table and keep retention bounded.
- Use Reporting providers and Visualization widgets in UI; widgets must not query SQLite.
- Do not add PDF/CSV export, external chart packages, cloud, predictive analytics, machine learning, notifications, wearables, Health Connect, or AI.

## Notification Engine Development

The Notification Engine lives under `lib/core/notifications` and is tested by:

```powershell
flutter test test\core\notification_engine_test.dart test\features\notification_settings_ui_test.dart
```

Notification development rules:

- Keep scheduling local, one-time, and bounded to a maximum seven-day horizon.
- Request Android notification permission only from explicit user intent; never prompt during startup.
- Use stable `m19:` IDs for SQLite upsert, Android replacement, stale cancellation, and deduplication.
- Keep private lock-screen text enabled by default and never place user values or task titles in notification payloads.
- Apply quiet hours before persistence or platform scheduling.
- Use inexact scheduling and the existing `reminders` table; do not add exact-alarm permission or a migration without a later ADR.
- Reconcile from settings, task categories/status, and interval dates without mutating upstream engines.
- Do not add remote push, background network work, delivery analytics, cloud, wearables, Health Connect, machine learning, or AI.

## Discipline Engine Development

The Discipline Engine lives under `lib/core/discipline` and is tested by:

```powershell
flutter test test\core\discipline_engine_test.dart
```

Discipline development rules:

- Use `DisciplineEngineService` to generate and persist snapshots.
- Keep score weights centralized in `DisciplineScoreWeights.defaults`.
- Keep priority, warning, and recommendation text deterministic and local.
- Read Planning, Health, and ritual task state through services/repositories, not widgets.
- Persist one `discipline_snapshots` row per local date.
- Use `disciplineSnapshotProvider` or dashboard state in UI code; do not query SQLite directly.
- Keep charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, and AI out until approved.

## Transformation Engine Development

The Transformation Engine lives under `lib/core/transformation` and is tested by:

```powershell
flutter test test\core\transformation_engine_test.dart
```

Transformation development rules:

- Use `TransformationEngineService` to load, generate, refresh, calculate, and persist snapshots.
- Use existing engine outputs only: Planning/Journey state, Discipline snapshots, Health summaries, Nutrition summaries, workout sessions, Appearance snapshots, and Recovery snapshots.
- Persist one `transformation_snapshots` row per local date through `TransformationSnapshotRepository`.
- Use `transformationEngineProvider`, `transformationSnapshotProvider`, or dashboard controller state in UI code; widgets must not query SQLite directly.
- Keep scoring, readiness, momentum, risk, and next action deterministic and local.
- Keep charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, Recovery analytics/history UI, and AI out until approved.

## Health Connect Integration Development

The Android adapter lives under `lib/core/health_connect` and is tested by:

```powershell
flutter test test/core/health_connect_engine_test.dart
flutter test test/features/health_connect_ui_test.dart
```

Health Connect development rules:

- Keep the adapter read-only and Android-only.
- Keep Android minSdk at 26 or newer and Android Gradle Plugin at a Health Connect client-compatible version.
- Request permissions only from the Health screen opt-in; reconciliation must never prompt.
- Keep initial reads bounded to 30 days and incremental reads overlapped before stable upsert.
- Persist normalized records and sync runs only through `HealthConnectRepository`.
- Preserve manual D365OS priority over imported movement, sleep, and individual vital metrics.
- Resolve multiple external sources deterministically before Health Engine consumption.
- Treat zero records, unavailable Health Connect, revoked permission, and companion-app gaps as graceful states.
- Do not add direct Urban Lyf/vendor SDKs, write-back, background/history/route/location access, cloud, analytics, or AI.
## Profile development
Use immutable UserProfile models and ProfileSetupCoordinator; UI must not access SQLite directly.

## Spatial Glass Home

The production Home is `features/dashboard/presentation/pages/spatial_glass_home_page.dart`. It consumes `userProfileProvider`, `executionDashboardProvider`, and the existing dashboard controller; it does not access repositories directly.

When changing the Home presentation, verify light/dark themes, 130% and 200% text scaling, reduced motion, reduced transparency, navigation clearance, semantic labels, and the three-layer blur ceiling.
