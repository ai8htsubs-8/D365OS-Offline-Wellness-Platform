# Profile Engine (Milestone 21)

D365OS stores one immutable, local `UserProfile` in SQLite schema V10. The profile is device-scoped and works offline. It contains identity preferences, goals, schedule, units, nutrition exclusions, exercise constraints, health/appearance modules, and local notification controls.

`ProfileMigrationService` creates one idempotent profile from legacy settings without deleting history. Migrated profiles preserve the historical curd/yogurt exclusion policy and show a non-blocking completion prompt. `ProfileSetupCoordinator` validates required fields before marking a profile complete.

Backup/restore is represented by `ProfileBackupService`; the caller must provide the existing encrypted local backup boundary. No account, cloud, analytics, advertising, or sensitive logging is introduced.
