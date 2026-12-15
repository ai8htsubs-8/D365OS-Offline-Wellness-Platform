# Notification Engine

Status: Authoritative
Date: 2026-07-18
Related: `ENGINE_RULES.md`, `Security.md`, `docs/adr/ADR-0019-Local-Notification-Engine.md`

## Purpose

The Notification Engine schedules private, local-only Android reminders from existing D365OS settings and task data. It uses `flutter_local_notifications`; it has no remote push provider, network dependency, cloud account, analytics, wearable, Health Connect, or AI integration.

## Permission and Privacy

Notifications are opt-in. The app initializes and reconciles an already-enabled schedule at startup and resume, but requests Android notification permission only after the user selects **Enable local reminders** in Notification settings.

Private lock-screen text is enabled by default. When enabled, every scheduled notification stores and displays only the generic title `D365OS reminder` and a generic instruction to open the app. Payloads contain only the notification kind and never contain measurements, scores, task titles, smoking counts, health readings, or other personal values.

## Bounded Scheduling

`NotificationScheduleEngine` creates one-time reminders for at most seven local calendar days. `NotificationEngineService` reconciles the desired schedule against locally persisted engine reminders at bootstrap, app resume, and settings changes.

Stable IDs use `m19:<kind>:<local-date>:<slot>`. Reusing the same ID replaces the Android schedule and upserts one row in the existing `reminders` table. Stale IDs are cancelled and disabled. Duplicate SQLite rows for the same stable ID are reduced to one retained row.

The engine uses inexact allow-while-idle scheduling. It does not request exact-alarm permission. Android boot receivers supplied by the local-notifications plugin restore scheduled reminders after supported reboot/package-replacement events.

## Reminder Rules

Default local-time rules are:

- Morning routine: daily at 06:30.
- Hydration: 09:00, 12:00, 15:00, and 18:00 when the water target is positive.
- Recovery: daily at 07:00.
- Workout: 17:30 when a fitness task exists for that date.
- Appearance: 08:00 when a grooming or scalp task exists for that date.
- Sleep: daily at 21:30.
- Smoking log: daily at 20:00 when smoking tracking is enabled.
- Missed-task check: 19:30 when pending tasks exist for that date.
- Progress photo: 08:30 when due from the configured interval and latest local photo date.
- Measurement: 08:45 when due from the configured interval and latest local measurement date.

Each kind can be disabled independently. The rule engine uses generic category content and never copies user task text into a notification.

## Quiet Hours

Quiet hours default to 22:00 through 06:00 and can be changed by the user. A reminder inside the quiet interval moves to the end of quiet hours. A moved reminder is dropped if it would fall outside the seven-day horizon.

## Persistence

Milestone 19 adds no database migration. `SqliteNotificationReminderRepository` reuses the V1 `reminders` table. `reminder_type` stores the stable engine ID, `repeat_policy` stores non-sensitive engine metadata, and `scheduled_time` stores the one-time UTC instant. The engine does not claim delivery and does not update `last_triggered_at` during reconciliation.

## Lifecycle

- App bootstrap reconciles only previously enabled reminders and never prompts.
- App resume refreshes the schedule from current local data.
- Enabling requests permission and schedules only after permission is granted.
- Disabling, permission revocation, category changes, quiet-hour changes, or changed engine data cancel stale schedules.
- Initialization or scheduling failures are local failures and do not prevent the main app from starting.

## Tests

```powershell
flutter test test\core\notification_engine_test.dart test\features\notification_settings_ui_test.dart
```

Full validation still requires analyzer, all tests, and the Android debug APK build.

## Exclusions

Remote push, cloud sync, analytics, delivery telemetry, exact alarms, background network work, wearables, Health Connect, predictive analytics, machine learning, and AI remain outside Milestone 19.
