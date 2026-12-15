# Database

D365OS now has a local SQLite database foundation. The database is offline-first, device-local, and designed for future backup/restore, 365-day planning, health-adjacent tracking, grooming, discipline, reporting, and audit modules.

## Runtime

- SQLite package: `sqflite`.
- Test runtime: `sqflite_common_ffi` for emulator-free database tests on Windows.
- Schema version: `9`.
- Foreign keys: enabled during database configuration.
- Timestamp format: ISO-8601 UTC strings.
- Daily tracking format: `yyyy-MM-dd` local-date strings.

## Tables

Version 1 creates the foundational tables:

1. `app_settings`
2. `security_profile`
3. `daily_plans`
4. `ritual_tasks`
5. `workout_sessions`
6. `workout_exercises`
7. `step_logs`
8. `health_readings`
9. `water_logs`
10. `sleep_logs`
11. `nutrition_logs`
12. `body_measurements`
13. `progress_photos`
14. `grooming_logs`
15. `scalp_care_logs`
16. `smoking_logs`
17. `reminders`
18. `achievements`
19. `reports`
20. `backup_records`
21. `audit_logs`

Version 2 adds planning persistence tables:

22. `mission_instances`
23. `routine_instances`
24. `execution_plans`

Version 3 adds discipline history:

25. `discipline_snapshots`

Version 4 adds exercise planning support:

26. `workout_plans`

Version 5 adds transformation snapshots:

27. `transformation_snapshots`

Version 6 adds appearance engine persistence:

28. `appearance_routine_logs`
29. `appearance_snapshots`

Version 7 adds recovery snapshots and a Discipline recovery score column:

30. `recovery_snapshots`

Version 8 adds insight snapshots:

31. `insight_snapshots`

Version 9 adds Health Connect import persistence:

32. `health_connect_records`
33. `health_connect_sync_runs`

## Relationships

- `ritual_tasks.daily_plan_id` references `daily_plans.id` with `ON DELETE SET NULL`.
- `workout_exercises.workout_session_id` references `workout_sessions.id` with `ON DELETE CASCADE`.
- `execution_plans.mission_instance_id` references `mission_instances.id` with `ON DELETE CASCADE`.
- `discipline_snapshots.snapshot_date` is unique and stores one deterministic snapshot per local date.
- `workout_plans.identifier` is unique and stores reusable local workout plans.
- `transformation_snapshots.snapshot_date` is unique and stores one deterministic transformation snapshot per local date.
- `appearance_snapshots.snapshot_date` is unique and stores one deterministic appearance snapshot per local date.
- `recovery_snapshots.snapshot_date` is unique and stores one deterministic recovery snapshot per local date.
- `insight_snapshots.snapshot_date` is unique and stores one deterministic insight snapshot per local date.
- `health_connect_records` is unique by provider, external ID, and metric type.

Other module data is intentionally loosely coupled at the schema level until feature-specific business rules are approved.

## Indexes

Schema versions create indexes for common date and relationship lookups:

- `idx_daily_plans_plan_date`
- `idx_ritual_tasks_task_date`
- `idx_ritual_tasks_daily_plan_id`
- `idx_workout_sessions_session_date`
- `idx_workout_plans_identifier`
- `idx_workout_exercises_session`
- `idx_step_logs_log_date`
- `idx_health_readings_date_metric`
- `idx_health_connect_records_date_metric`
- `idx_health_connect_records_source`
- `idx_health_connect_sync_completed`
- `idx_water_logs_log_date`
- `idx_sleep_logs_sleep_date`
- `idx_nutrition_logs_log_date`
- `idx_body_measurements_measurement_date`
- `idx_progress_photos_photo_date`
- `idx_grooming_logs_log_date`
- `idx_scalp_care_logs_log_date`
- `idx_smoking_logs_log_date`
- `idx_reminders_scheduled_time`
- `idx_audit_logs_created_at`
- `idx_mission_instances_date`
- `idx_routine_instances_date`
- `idx_execution_plans_date`
- `idx_discipline_snapshots_date`
- `idx_transformation_snapshots_date`
- `idx_transformation_snapshots_overall_score`
- `idx_transformation_snapshots_risk_level`
- `idx_appearance_routine_logs_date`
- `idx_appearance_routine_logs_category_action`
- `idx_appearance_snapshots_date`
- `idx_appearance_snapshots_score`
- `idx_recovery_snapshots_date`
- `idx_recovery_snapshots_score`
- `idx_recovery_snapshots_status`
- `idx_insight_snapshots_date`
- `idx_insight_snapshots_category`
- `idx_insight_snapshots_severity`

## Models

Foundational table models live under `lib/core/database/models`. Engine-owned snapshot and history models live with their owning modules, such as `lib/core/transformation`, `lib/core/appearance`, `lib/core/recovery`, and `lib/core/insights`. Core repository models support `fromMap`, `toMap`, `copyWith`, and equality where applicable. Database-facing enum values are stored as enum `name` strings.

## Repositories

Foundational repository interfaces and SQLite implementations live under `lib/core/database/repositories`. Engine-owned repositories live with their owning modules.

Implemented repository surfaces:

- `AppSettingsRepository`
- `SecurityProfileRepository`
- `DailyPlanRepository`
- `RitualTaskRepository`
- `WorkoutRepository`
- `StepLogRepository`
- `HealthReadingRepository`
- `WaterLogRepository`
- `SleepLogRepository`
- `NutritionLogRepository`
- `BodyMeasurementRepository`
- `ProgressPhotoRepository`
- `GroomingRepository`
- `ScalpCareRepository`
- `SmokingLogRepository`
- `ReminderRepository`
- `SqliteNotificationReminderRepository` owns Milestone 19 engine rows in the existing `reminders` table. It upserts stable `m19:` IDs, removes duplicate rows for one ID, disables stale schedules, and stores only non-sensitive notification metadata.
- `AchievementRepository`
- `ReportRepository`
- `ReportingRepository` owns bounded, regenerable Milestone 18 summaries in the existing `reports` table. It upserts the same type/date range and retains the latest 24 rows per report period.
- `BackupRecordRepository`
- `AuditLogRepository`

Repositories provide basic create, read, list, range/date lookup, update, delete, or soft-delete operations where applicable. They intentionally avoid business logic. Milestone 20 adds `HealthConnectRepository` for stable import upserts, date/range reads, source discovery, and sync-run persistence.

Planning Engine uses these tables through `MissionInstanceRepository`, `RoutineInstanceRepository`, and `ExecutionPlanRepository` under `lib/core/planning/repositories`. Exercise Engine uses `WorkoutSessionRepository` under `lib/core/exercise/repositories` for workout plans, sessions, and exercise records. Transformation Engine uses `TransformationSnapshotRepository` under `lib/core/transformation/repositories` for daily cross-engine snapshots. Appearance, Recovery, and Insights use their module repositories under `lib/core/appearance`, `lib/core/recovery`, and `lib/core/insights` for daily snapshots.

## Seed Strategy

`DatabaseSeeder` supports explicit seed calls only. Nothing seeds automatically on every launch.

Default settings:

- `app_name = D365OS`
- `steps_target = 8000`
- `water_target_ml = 3000`
- `sleep_target_minutes = 420`
- `workout_days_per_week = 5`
- `buzz_cut_interval_days = 14`
- `beard_trim_interval_days = 7`
- `progress_photo_interval_days = 30`
- `measurement_interval_days = 7`
- `smoking_tracking_enabled = true`

Default achievement definitions:

- `first_day_completed`
- `seven_day_streak`
- `thirty_day_streak`
- `first_workout_completed`
- `first_10000_steps_day`
- `first_smoke_reduction_day`
- `first_month_completed`

The 365-day plan seeder accepts a configurable start date and creates only `daily_plans` rows with planned status. It uses these phases:

- Phase 1: Days 1-30, Foundation Reset
- Phase 2: Days 31-90, Discipline Build
- Phase 3: Days 91-180, Strength & Fat Loss
- Phase 4: Days 181-270, Performance Upgrade
- Phase 5: Days 271-365, Maintenance & Identity

## Migration Strategy

- `D365DatabaseSchema.version` is the current schema version.
- `MigrationV1` creates all version-1 tables and indexes with `IF NOT EXISTS` where possible.
- `MigrationV2` adds mission, routine, and execution-plan persistence for the Planning Engine.
- `MigrationV3` adds Discipline Engine snapshot history persistence.
- `MigrationV4` adds Exercise Engine workout plan storage and enriches workout session/exercise rows.
- `MigrationV5` adds Transformation Engine snapshot history persistence.
- `MigrationV6` adds Appearance Engine routine-log and snapshot persistence.
- `MigrationV7` adds Recovery Engine snapshot persistence and the Discipline `recovery_score` column.
- `MigrationV8` adds Insights Engine snapshot persistence.
- Future migrations should be additive, versioned, tested, and reversible by backup/restore rather than destructive downgrade.
- `PRAGMA foreign_keys = ON` is enabled during database configuration.

## Backup Considerations

The schema is local-file friendly. Backup exports should include:

- SQLite file or structured export.
- Schema version.
- App version.
- Export timestamp.
- Integrity checksum.
- Optional audit metadata.

Backup implementation remains a separate milestone.

## Privacy Notes

- All user data is local.
- No cloud sync is introduced.
- No analytics tables are present.
- No account identity is required.
- Audit logs are local operational records and must not store sensitive notes unless explicitly approved.
