# Modules

The platform includes the approved execution UI and the active core engines for Knowledge, Planning, Exercise, Nutrition, Health, Appearance, Recovery, Discipline, Transformation, Insights, Data Integrity, Visualization, Reporting, Notifications, and Android Health Connect integration. Reserved modules remain scaffolds until future approved milestones.

## Platform Modules

- `app.dart`: root Flutter application shell.
- `main.dart`: bootstrap entrypoint.
- `core/bootstrap`: app startup and lifecycle foundation.
- `core/config`: environment and dependency registration.
- `core/theme`: design tokens and Material themes.
- `core/router`: platform route declarations.
- `core/security`: local security services and authentication contracts.
- `core/database`: SQLite infrastructure, schema, migrations, models, and repositories.
- `core/rules`: reusable rule engine contracts without unapproved business rules.
- `core/notifications`: opt-in seven-day schedule generation, permission handling, private content, quiet hours, SQLite reminder persistence, Android scheduling, deduplication, cancellation, and lifecycle reconciliation.
- `core/health`: provider abstractions for manual, Health Connect, and future direct wearable inputs.
- `core/health_connect`: read-only Android adapter, permission flow, bounded sync, SQLite imports, deduplication, source resolution, and status.
- `core/health_engine`: manual-first health summary, entry service, calculators, validators, providers, and controllers.
- `core/discipline`: deterministic scoring, consistency, priority, warning, recommendation, and snapshot history engine.
- `core/exercise`: exercise definitions, workout templates, workout generation, session lifecycle, persistence, calculations, validation, providers, and Health/Discipline integration hooks.
- `core/nutrition`: food knowledge, meal templates, meal logging, target calculation, nutrition scoring, recommendations, validation, providers, and Planning/Exercise/Health/Discipline integration hooks.
- `core/transformation`: cross-engine daily transformation snapshots, score composition, readiness, momentum, risk, next action, persistence, providers, Appearance and Recovery input, and Progress integration.
- `core/recovery`: recovery snapshots, factor targets, scoring, readiness, risk, momentum, trend, warnings, recommendations, persistence, providers, and Recovery tab integration.
- `core/insights`: deterministic pattern detection, trend summaries, warnings, recommendations, insight snapshot persistence, providers, and Progress integration.
- `core/data_integrity`: review, correction, delete, undo, audit logging, validation, history, recalculation planning, providers, and Review integration.
- `core/visualization`: display-only models, severity mapping, service adapters, providers, and Material 3 widgets for dashboard visualization surfaces.
- `core/reporting`: bounded 7-day and 30-day local summaries, existing snapshot adapters, derived report persistence, validation, and providers.
- `core/appearance`: visible transformation routines, 1-guard buzz cut scheduling, beard/scalp/skin care, progress photo metadata, scoring, validation, repositories, providers, and Appearance tab integration.
- `core/backup`: backup and restore contracts without implementation.
- `core/logging`: local logging and crash logging.
- `core/settings`: strongly typed settings and repository contracts.
- `core/exceptions`: app exceptions, failures, and result type.
- `core/utilities`: reusable utility helpers.

## Reserved Feature Modules

The following feature folders remain reserved for future approved milestones unless already used by the active dashboard shell:

- `auth`
- `dashboard` (active execution UI)
- `rituals`
- `tasks`
- `steps`
- `water`
- `sleep`
- `measurements`
- `progress`
- `grooming`
- `scalp`
- `smoking`
- `reports` (active authenticated local reporting surface)
- `settings` (active grouped authenticated settings surface)
- `backup`
- `watch`

## Boundary Rules

- Platform services may not initialize feature modules.
- Feature modules may depend on platform contracts.
- Platform contracts must not import feature presentation code.
- Database infrastructure must not change schema without migration approval.
- Widgets must not query SQLite directly.
- Domain engines expose services and providers, not widgets. Visualization is the approved display-only widget boundary.

## Knowledge Engine Module

`core/knowledge` is the reusable definition layer for D365OS. It owns habit definitions, routine definitions, phase definitions, mission templates, rule templates, task templates, recommendation templates, scoring definitions, domain templates, and the Nutrition food policy.

Feature modules must request definitions from `KnowledgeRepository` or `KnowledgeService` instead of embedding domain truth directly. The no-curd rule lives in `core/knowledge/nutrition/nutrition_food_policy.dart`.

## Active Execution Feature Module

`features/dashboard` owns the approved execution experience:

- `application/execution_dashboard_controller.dart`: Riverpod controller and state models for execution UI data.
- `presentation/pages/application_shell_page.dart`: state-preserving five-destination Home, Plan, Health, Progress, and More shell. The Home destination renders the production Spatial Glass page; Plan holds full routine/task detail; Progress composes approved Visualization outputs.
- `presentation/pages/more_page.dart`: responsive secondary navigation for Workout, Nutrition, Appearance, Recovery, Reports, Review, Notifications, Settings, Future, Health Connect Status, and About.
- `presentation/pages/spatial_glass_home_page.dart`: production Spatial Glass Home surfaces, semantic depth tokens, and shell navigation bar.
- `presentation/pages/settings_page.dart`: grouped Security, Notifications, Health, Appearance, System, and About controls.
- `presentation/pages/secondary_pages.dart`: authenticated Health Connect Status, Future boundary, About, and shared secondary-page framing.
- `presentation/pages/workout_page.dart`: Workout tab consuming Exercise Engine providers and completion controller.
- `presentation/pages/nutrition_page.dart`: Nutrition tab consuming Nutrition Engine providers and quick-log controller.
- `presentation/pages/health_page.dart`: grouped Health tab consuming Health Engine providers and tracker controllers without changing health rules.
- `presentation/pages/appearance_page.dart`: Appearance tab consuming Appearance Engine providers and metadata-only photo controllers.
- `presentation/pages/recovery_page.dart`: Recovery tab consuming Recovery Engine providers for current-day readiness, factors, warnings, recommendations, and next action.
- `presentation/pages/review_page.dart`: Review route consuming Data Integrity providers for search, history, corrections, audit, and integrity issues.
- `presentation/widgets/dashboard_widgets.dart`: reusable mission, routine, task, progress, journey, status, empty, error, and loading widgets.

The dashboard feature may consume core providers and controllers. Presentation widgets must not query SQLite directly.

## Health Engine Module

`core/health_engine` owns the approved manual health domain layer:

- `HealthEngineService` coordinates existing SQLite repositories.
- `HealthSummary` exposes movement, hydration, sleep, smoking, measurement, vitals, nutrition totals, warnings, and recommendations.
- `HealthCompletionCalculator` owns completion percentages and smoking reduction signal logic.
- `HealthInputValidator` validates manual entry ranges before persistence.
- Riverpod providers expose the service, today's summary, and entry controllers.

Health may summarize local nutrition logs and resolved Health Connect imports, but Nutrition Engine owns food decisions and meal recommendations. Manual entries override imported movement, sleep, and vitals. Direct smartwatch-vendor sync, cloud, and AI remain outside the module.

## Health Connect Integration Module

`core/health_connect` owns optional Android ingestion:

- `FlutterHealthConnectClient` maps approved read-only platform types.
- `HealthConnectSyncService` owns opt-in, bounded 30-day/incremental sync, no-data fallback, and lifecycle reconciliation.
- `HealthConnectRepository` persists normalized records and sync runs in schema version 9.
- `HealthConnectConflictResolver` prevents cross-source daily double counting and ranks automatic, active, unknown, then external manual records.
- The Health Connect Status route shows availability, permission, source, last-sync counts, and a manual Sync now action.

The module does not use direct Urban Lyf/vendor APIs, write Health Connect data, request background/history/route/location access, call cloud services, collect analytics, or use AI.

## Exercise Engine Module

`core/exercise` owns the approved local workout domain layer:

- `ExerciseDefinition`, `ExerciseGroup`, `ExerciseSet`, `ExerciseRecord`, `WorkoutPlan`, `WorkoutSession`, `WorkoutSummary`, `WorkoutRecommendation`, and `RecoveryStatus` define the immutable domain surface.
- `ExerciseLibrary` stores reusable exercise definitions.
- `WorkoutPlanTemplates` stores Beginner, Fat Loss, Muscle Gain, Maintenance, Recovery, Office Day, and Travel Day templates.
- `WorkoutCalculator` estimates duration, calories, steps, and distance.
- `WorkoutSessionRepository` persists plans, sessions, and records.
- `WorkoutEngineService` generates today's workout, manages session lifecycle, updates planning tasks, and writes movement/calorie output through Health Engine.
- Riverpod providers expose the service, today's workout, session history, and page completion controller.

Exercise may influence Nutrition targets through completed workout sessions, but Exercise does not own food or meal decisions.

## Nutrition Engine Module

`core/nutrition` owns the approved local nutrition domain layer:

- `FoodDefinition`, `MealDefinition`, `MealTemplate`, `MealInstance`, `MealLog`, `NutritionSummary`, `NutritionTarget`, `NutritionRecommendation`, `NutritionWarning`, `HydrationRecommendation`, `MacroSummary`, and `FoodCategory` define the immutable domain surface.
- `NutritionFoodKnowledgeBase` stores Andhra-style, South Indian, common Indian, protein, vegetable, fruit, healthy fat, complex carbohydrate, beverage, supplement, snack, and recovery food definitions.
- `NutritionFoodPolicy` lives in Knowledge Engine and blocks `Curd`, `Yogurt`, and `Yoghurt` from recommendations and logs.
- `NutritionMealTemplates` stores Fat Loss, Muscle Gain, Maintenance, Recovery, Office Day, Travel Day, Weekend, Rest Day, and High Activity Day templates.
- `NutritionEngineRepository` persists meal logs through the existing `nutrition_logs` table.
- `NutritionEngineService` loads summaries, calculates score and completion, selects meal templates, handles quick logging, updates nutrition tasks, and integrates workout context.
- Riverpod providers expose service, summary, templates, quick foods, and quick-log controller.

The module is local-only and non-AI. Charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, OCR, and barcode scanning are reserved for future approved milestones.

## Recovery Engine Module

`core/recovery` owns the approved deterministic recovery-readiness layer:

- `RecoverySnapshot`, `RecoveryScore`, `RecoveryReadiness`, `RecoveryRecommendation`, `RecoveryWarning`, `RecoveryFactor`, `RecoveryTarget`, `RecoveryHistory`, `RecoveryTrend`, and `RecoveryStatus` define the immutable domain surface.
- `RecoveryKnowledgeBase` stores factor targets and weights.
- `RecoveryScoreCalculator` owns score, readiness, risk, consistency, momentum, trend, and status calculations.
- `RecoveryRecommendationGenerator` owns deterministic warnings, recommendations, and next recovery action.
- `RecoverySnapshotRepository` persists one snapshot per local date in `recovery_snapshots`.
- `RecoveryEngineService` reads Planning, Health, Exercise, Nutrition, Appearance, task state, and Recovery history and refreshes snapshots after approved local changes.
- Riverpod providers expose service, snapshot, dashboard state, and change tokens.

Recovery may guide Planning intensity without regenerating plans, contribute to Discipline, and feed Transformation. Charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, Recovery history UI, and AI remain outside the module.

## Insights Engine Module

`core/insights` owns the approved deterministic analysis layer:

- `InsightSnapshot`, `Insight`, `InsightCategory`, `InsightSeverity`, `InsightPattern`, `InsightTrend`, `InsightRecommendation`, `InsightWarning`, `InsightSummary`, and `InsightHistory` define the immutable domain surface.
- `InsightsTrendCalculator` owns 7-day trend, 30-day trend, and current streak calculations.
- `InsightPatternDetector` owns deterministic pattern detection.
- `InsightSummaryGenerator`, `InsightWarningGenerator`, and `InsightRecommendationGenerator` own template output.
- `InsightSnapshotRepository` persists one snapshot per local date in `insight_snapshots`.
- `InsightsEngineService` reads approved engine outputs and persists only Insight snapshots.
- Riverpod providers expose service, snapshot, and dashboard state.

Insights explains patterns but does not modify upstream data, regenerate plans, build charts or reports, use cloud services, run predictive analytics, use machine learning, or generate AI text.


## Visualization Engine Module

`core/visualization` owns the approved display-only foundation:

- `VisualizationMetric`, `VisualizationCard`, `VisualizationGauge`, `VisualizationRing`, `VisualizationTrend`, `VisualizationTimelineItem`, `VisualizationHeatmapCell`, `VisualizationKpi`, `VisualizationSeverity`, and `VisualizationState` define immutable display models.
- `VisualizationCalculator` owns percentage clamping, labels, and display severity mapping.
- `VisualizationValidator` normalizes display input values.
- `VisualizationEngineService` converts existing Transformation, Recovery, Discipline, Health, and Insights outputs into reusable visualization models.
- Riverpod providers expose service assembly only.
- `KpiCard`, `ProgressRing`, `ScoreGauge`, `TrendSummaryCard`, `TimelinePreview`, `SeverityBadge`, `MetricTile`, and `InsightTile` render Material 3/dark-theme friendly display surfaces.

Visualization does not write SQLite, own business scoring formulas, build full reports, export PDF/CSV, add chart packages, schedule notifications, integrate wearables or Health Connect, call cloud services, run analytics, or use AI.

## Reporting Engine Module

`core/reporting` owns bounded local period summaries:

- `ReportingPeriod`, `ReportingDay`, and `LocalReport` define immutable report inputs and outputs.
- `SnapshotReportingDataSource` adapts existing Transformation, Recovery, Discipline, and Insights snapshots without mutating them.
- `ReportingEngineService` creates display averages, recorded first-to-latest trends, and recent insight timeline items using Visualization models.
- `ReportingRepository` upserts derived summaries in the existing `reports` table and retains the latest 24 reports per period.
- Riverpod providers expose report generation and recent reports to the authenticated Reports surface.

Reporting is limited to 7-day and 30-day periods. It does not export files, add external chart packages, mutate upstream engines, introduce scoring formulas, call cloud services, or use predictive analytics, machine learning, or AI.

## Notification Engine Module

`core/notifications` owns bounded local Android reminders:

- `NotificationScheduleEngine` creates at most seven days of approved reminders from local settings, task categories/status, and photo/measurement interval dates.
- `NotificationEngineService` owns permission-aware reconciliation, stable-ID replacement, stale cancellation, and settings changes.
- `SqliteNotificationReminderRepository` reuses the V1 `reminders` table and collapses duplicate stable IDs.
- `FlutterLocalNotificationService` initializes one Android reminder channel and uses inexact one-time schedules.
- `NotificationPermissionManager` requests permission only after explicit user intent.
- `NotificationPreferencesStore` persists opt-in state, private lock-screen text, quiet hours, and enabled reminder kinds.
- The authenticated Notification settings page exposes permission state, schedule count, privacy, quiet hours, category controls, and manual reconciliation.

Notifications do not mutate upstream engines, infer delivery, use exact alarms, send remote push, run background network work, call cloud services, integrate wearables or Health Connect, collect analytics, or use AI.

## Data Integrity Engine Module

`core/data_integrity` owns the approved review and correction layer:

- `AuditEntry`, `CorrectionRequest`, `CorrectionResult`, `RecalculationSummary`, `IntegrityCheck`, `IntegrityIssue`, and `HistoryEntry` define the immutable domain surface.
- `DataIntegrityRepository` reads and updates approved existing SQLite tables and writes Data Integrity audit records to `audit_logs`.
- `DataIntegrityValidator` detects negative values, future dates, duplicates, conflicting measurements, invalid ranges, and impossible values.
- `DataIntegrityRecalculationCoordinator` limits refresh work to affected Health, Recovery, Discipline, Transformation, and Insights components.
- `DataIntegrityService` orchestrates review, edit, delete, undo, audit, validation, and recalculation.
- Riverpod providers expose service, history, audit, recalculation, and integrity check state to the Review tab.

Data Integrity is local-only and deterministic. It does not build reports, charts, notifications, Health Connect, smartwatch sync, cloud, analytics, predictive analytics, machine learning, OCR, barcode scanning, image analysis, or AI.

## Discipline Engine Module

`core/discipline` owns the approved deterministic decision layer:

- `DisciplineSnapshot` records daily score, components, consistency, warnings, recommendations, and next priority.
- `DisciplineScoreCalculator` and `DisciplineScoreWeights` own score calculation.
- `DisciplineConsistencyCalculator` owns success rates and streaks.
- `DisciplineSnapshotRepository` persists one snapshot per date.
- `DisciplineEngineService` reads Planning, Health, and task state and generates snapshots.
- Riverpod providers expose service and snapshot access for dashboard integration.

Discipline may score Health nutrition completion, Nutrition task completion, and Recovery score, but it must not override Nutrition or Recovery Engine decisions. Charts, reports, notifications, Health Connect, smartwatch sync, cloud, analytics, and AI remain outside the module.

## Transformation Engine Module

`core/transformation` owns the approved deterministic cross-engine daily state:

- `TransformationSnapshot`, `TransformationScore`, `TransformationSignal`, `TransformationRecommendation`, `TransformationRisk`, `TransformationMomentum`, `TransformationReadiness`, `TransformationTrend`, and `TransformationNextAction` define the immutable domain surface.
- `TransformationScoreCalculator` owns overall score, adherence, recovery readiness, weekly momentum, risk, and next-action logic.
- `TransformationSnapshotRepository` persists one snapshot per date in `transformation_snapshots`.
- `TransformationEngineService` reads Planning/Journey, Discipline, Health, Exercise, Nutrition, Appearance, and Recovery outputs and generates snapshots.
- Riverpod providers expose the service, today's snapshot, and dashboard snapshot access.

Transformation may provide future input to approved reporting or advisory milestones, but it does not build charts, reports, AI, cloud, Health Connect, smartwatch behavior, or Recovery analytics/history UI.

## Appearance Engine Module

`core/appearance` owns the approved visible transformation layer:

- `AppearanceSnapshot`, `AppearanceRoutine`, `AppearanceTask`, `BeardProfile`, `ScalpProfile`, `SkinProfile`, `BuzzCutSchedule`, `ProgressPhotoSession`, `AppearanceRecommendation`, `AppearanceScore`, `AppearanceWarning`, and `AppearanceGoal` define the immutable domain surface.
- `AppearanceKnowledgeBase` stores Beard, Buzz Cut, Scalp, Skin, Face, Teeth, Hands, Feet, Fragrance, Clothing foundation, and Confidence foundation routines.
- `AppearanceScoreCalculator` owns routine completion, consistency, photo compliance, buzz cut, beard, skin, scalp, and overall scoring.
- `AppearanceEngineService` records routines, calculates 1-guard buzz cut schedule, manages metadata-only photo entries, exposes Planning tasks, and refreshes snapshots.
- Riverpod providers expose service, snapshot, dashboard state, change tokens, and controllers.

Appearance is local-only and deterministic. It does not build image analysis, face recognition, cloud sync, charts, reports, smartwatch behavior, Health Connect behavior, medical diagnosis, or surgical planning.
## Profile and personalization
The Profile Engine owns profile validation, migration, module toggles, and deterministic context.
