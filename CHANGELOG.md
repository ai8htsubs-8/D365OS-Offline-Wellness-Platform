# Changelog

## Unreleased - Milestone 20.5

- Replaced the ten-item bottom bar with a focused Home, Plan, Health, Progress, and More information architecture.
- Reworked Home around the current mission, next best action, compact progress, and critical tasks, with full execution detail moved to Plan.
- Grouped Health and Settings content, simplified Progress around Visualization Engine outputs, and improved Review history, correction, audit, integrity, and search surfaces.
- Added responsive More navigation, calmer theme hierarchy, semantic loading skeletons, and large-text/narrow-screen widget coverage.
- Kept all engines, business rules, persistence, integrations, and Milestone 20 behavior unchanged.

## Milestone 20

- Added optional read-only Android Health Connect synchronization for movement, vitals, sleep, and workouts.
- Added explicit permission opt-in, bounded 30-day import, stable-record deduplication, source priority, manual-entry overrides, last-sync status, and offline fallback.
- Added schema version 9 import/sync storage, Health screen controls, Android Health Connect manifest configuration, tests, HealthConnectEngine documentation, and ADR-0020.
- Raised the Android minimum SDK from 24 to 26 and Android Gradle Plugin from 8.7.3 to 8.9.2 to satisfy the Health Connect client build requirements.
- Kept direct Urban Lyf/vendor integration, cloud, background sync, write-back, analytics, and AI out of scope.

## Milestone 19

- Activated the local-only Notification Engine with a bounded seven-day schedule.
- Added opt-in Android permission handling, quiet hours, private lock-screen text, per-category controls, stable-ID deduplication, and stale cancellation.
- Added morning, hydration, workout, sleep, smoking-log, recovery, appearance, progress-photo, measurement, and missed-task reminder rules.
- Added Notification settings UI, Android boot restoration, engine/persistence/widget tests, and ADR-0019.

## Milestone 18

- Added bounded offline 7-day and 30-day Reporting Engine summaries.
- Added idempotent, retained local report persistence using the existing reports table.
- Added authenticated Reports UI using Visualization Engine components.
- Added Reporting Engine, persistence, and widget tests plus ADR-0018.

## 0.1.0 - 2026-07-05

- Created Android-first Flutter project foundation.
- Added enterprise feature-first folder structure.
- Added offline-first architecture documentation.
- Added root project governance files.
- Added prompt library for future architecture, Flutter, UI, database, and testing work.
- Removed generated Flutter counter demo code and demo widget test.
