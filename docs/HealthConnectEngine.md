# Health Connect Integration Engine

Milestone 20 adds an optional read-only Android Health Connect adapter to D365OS. The integration imports records into SQLite and then operates offline. Manual tracking remains available whether Health Connect, a watch, or a companion app is present.

## Approved Scope

- Android Health Connect only.
- Explicit user opt-in and permission handling.
- Steps, distance, total calories burned, heart rate, resting heart rate, sleep sessions, blood oxygen saturation, HRV RMSSD, and workout sessions where providers expose them.
- Bounded 30-day initial import and overlapping incremental synchronization.
- Stable external-record deduplication.
- Source-priority and manual-entry conflict resolution.
- Last-sync state, source names, fetched/inserted counts, and graceful no-data status.
- Startup and resume reconciliation only after opt-in.

Direct Urban Lyf, smartwatch-vendor, cloud, Google Fit, background sync, historical-data permission, write-back, exercise routes, location, analytics, and AI are outside Milestone 20.

The selected Android client requires API 26 or newer and Android Gradle Plugin 8.9.1 or newer. This milestone uses minSdk 26 and AGP 8.9.2; the existing Gradle 8.12 wrapper remains compatible.

## Permission Policy

The app requests access only when the user enables Health Connect from the Health screen. Startup and resume never display permission prompts.

The Android manifest declares read access for the approved types plus activity recognition for movement data. It does not declare write, background-read, health-history, route, location, or exact-alarm permissions.

Disabling the D365OS switch pauses synchronization without deleting local manual entries or silently changing operating-system permissions.

## Data Flow

    Health Connect provider apps
      -> Flutter Health Connect client
      -> HealthConnectSyncService
      -> health_connect_records
      -> HealthConnectConflictResolver
      -> HealthEngineService
      -> HealthSummary / Health UI

Widgets call a controller. The controller calls the sync service. The service owns permission-aware reconciliation and repository writes. The Health Engine reads only the resolved local snapshot.

## Persistence and Deduplication

Schema version 9 adds:

- health_connect_records: normalized imported records with provider ID, stable external ID, metric, time range, source, recording method, and optional workout metadata.
- health_connect_sync_runs: bounded sync audit state with timestamps, result state, counts, message, and failure detail.

The unique key is provider ID plus external ID plus metric type. A repeated import updates the existing row rather than creating a duplicate. If a provider does not return an ID, the adapter derives a deterministic SHA-256 ID from the type, source, interval, and value.

## Source Priority and Conflicts

D365OS manual entries are authoritative:

- A manual step entry replaces imported steps, distance, and calories for that local day.
- A manual sleep entry replaces imported sleep duration for that local day.
- A manual vital reading replaces the corresponding imported vital.

For multiple Health Connect sources, the resolver ranks recording methods:

1. Automatic.
2. Active.
3. Unknown.
4. Manual records entered outside D365OS.

Additive daily metrics select one source group before summing so two companion apps do not double-count the same wearable activity. Ties resolve by stable source ID. Point-in-time vitals select the latest record, then recording priority, then source ID.

## Synchronization

The first sync reads at most 30 days, matching Health Connect default history limits without requesting expanded history access. Later syncs overlap the previous completion time by 24 hours and upsert stable IDs.

Imported records remain usable offline. Availability, permission denial, provider update requirements, or platform exceptions create a visible status without deleting prior imports or blocking manual workflows.

## Urban Lyf Verification

D365OS does not call Urban Lyf directly. After installing on a supported Android device:

1. Enable sharing in the Urban Lyf companion app if it supports Health Connect.
2. Enable Health Connect in D365OS and approve the requested read types.
3. Run Sync now.
4. Check the displayed source names and fetched count.

A successful zero-record sync means no approved records were exposed during the bounded window. This is a graceful fallback, not permission to add a vendor SDK.

## Testing

    flutter test test/core/health_connect_engine_test.dart
    flutter test test/features/health_connect_ui_test.dart
