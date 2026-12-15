# Health Engine

Milestone 7 adds the manual Health Engine Foundation for D365OS. Milestone 11 extends the summary with local Nutrition contribution fields. Milestone 20 adds optional read-only Health Connect inputs while preserving manual-entry authority and local deterministic summaries.

## Scope

Implemented in this milestone set:

- Today's health summary loading.
- Manual water, sleep, steps, smoking, body measurement, and vital reading entry.
- Completion calculation for movement, hydration, sleep, nutrition contribution, and overall health readiness.
- Smoking reduction signal compared with the previous logged day.
- Health tab UI with summary cards and manual entry sheets.
- Daily Operating integration through `ritual_tasks.actual_value` and `ritual_tasks.actual_unit` updates when matching tasks exist.
- Resolved local Health Connect movement, sleep, vital, and workout inputs after explicit opt-in.

Explicitly out of scope:

- Direct smartwatch-vendor synchronization.
- Charts and reports.
- AI coaching.
- Cloud sync.
- Notification scheduling or reminder content.

## Package Layout

`lib/core/health_engine` owns the service layer:

- `models/health_summary.dart`: `HealthSummary`, `SleepQuality`, and `SmokingReductionSignal`.
- `services/health_engine_service.dart`: use-case facade for loading summaries and saving manual entries.
- `repositories/health_engine_repositories.dart`: exports the existing database repositories used by the engine.
- `calculators/health_completion_calculator.dart`: completion and reduction calculations.
- `validators/health_input_validator.dart`: input range validation before persistence.
- `providers/health_engine_providers.dart`: Riverpod service, summary, repository, and tracker controller providers.
- `health_engine.dart`: public barrel export.

`lib/core/health_connect` owns the optional Android adapter, permission flow, local imports, deduplication, source resolution, status, and fallback behavior. See `HealthConnectEngine.md`.

## Data Flow

```text
HealthPage
  -> tracker controller provider
  -> HealthEngineService
  -> existing SQLite repository
  -> healthSummaryProvider invalidation
  -> HealthPage refresh
```

Presentation code must not call SQLite directly. New health UI should call controller providers only. Health may read `nutrition_logs` and resolved `health_connect_records`; Nutrition Engine owns food decisions and recommendations. Manual D365OS movement, sleep, and vital entries override corresponding imports.

## Summary Fields

`HealthSummary` exposes the approved milestone surface:

- Date and targets: `localDate`, `stepsTarget`, `waterTargetMl`, `sleepTargetMinutes`.
- Movement: `steps`, `stepsCompletionPercent`, `distanceKm`, `caloriesBurned`.
- Hydration: `waterMl`, `waterCompletionPercent`.
- Sleep: `sleepMinutes`, `sleepCompletionPercent`, `sleepQuality`.
- Smoking: `cigaretteCount`, `smokingTracked`, `smokingReductionSignal`.
- Measurements: `weightKg`, `waistIn`, `chestIn`, `bicepsIn`, `neckIn`, `bodyFatPercent`.
- Vitals: `latestHeartRate`, `latestRestingHeartRate`, `latestSpo2`, `latestStress`, `latestHrv`.
- Nutrition contribution: `nutritionCalories`, `nutritionProteinG`, `nutritionCarbsG`, `nutritionFatG`, `nutritionCompletionPercent`.
- Guidance: `overallHealthCompletionPercent`, `warnings`, `recommendations`.

## Daily Operating Integration

After a manual health entry is saved, `HealthEngineService` reloads the current summary and updates matching `ritual_tasks` for the same local date:

- Water tasks receive total ml.
- Sleep tasks receive total minutes.
- Movement tasks receive total steps.
- Smoking tasks receive cigarette count.
- Measurement tasks receive the first available measurement value.

Nutrition entries are saved through Nutrition Engine. Health reads the resulting local nutrition logs for summary contribution only.

## Testing

Focused health engine checks:

```powershell
flutter test test\core\health_engine_test.dart
```

UI shell checks:

```powershell
flutter test test\features\execution_ui_test.dart
```
