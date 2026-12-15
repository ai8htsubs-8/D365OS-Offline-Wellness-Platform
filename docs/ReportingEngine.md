# Reporting Engine

Status: Authoritative
Date: 2026-07-18
Related: `ENGINE_RULES.md`, `VisualizationEngine.md`, `docs/adr/ADR-0018-Local-Reporting-Engine.md`

## Purpose

The Reporting Engine creates bounded 7-day and 30-day summaries from existing local Transformation, Recovery, Discipline, and Insights snapshots. It is a read-only consumer of upstream engine outputs and persists only derived, regenerable report summaries in the existing `reports` table.

## Module Location

`lib/core/reporting/` contains immutable reporting models, range validation, snapshot adapters, SQLite report persistence, service orchestration, and Riverpod providers. The authenticated `/reports` feature surface lives under `features/dashboard/presentation/pages/reports_page.dart`.

## Inputs and Outputs

Inputs are existing daily snapshots only:

- Transformation overall score.
- Recovery overall score.
- Discipline overall score.
- Existing Insights titles, messages, and severities.

Outputs are `LocalReport` records containing Visualization Engine KPI, trend, and timeline models. Period averages are display aggregations of recorded scores, not new business scores. Trend direction compares the first and latest recorded values and does not predict future behavior.

## Persistence and Retention

Reports reuse the existing V1 `reports` table, so Milestone 18 adds no schema migration. Generation is idempotent for the same report type and date range. Each period retains the latest 24 derived reports; older derived summaries are removed because they can be regenerated from authoritative snapshots.

The service reads at most 30 calendar days and the UI renders at most three KPIs, three trends, and four insight timeline items. No unbounded history is held in widget state.

## User Workflow

The Progress page opens the authenticated Reports route. Users select 7 or 30 days, review period coverage, averages, recorded trend direction, and recent deterministic insight summaries, and may regenerate the selected report.

## Restrictions

Reporting does not mutate upstream engines, regenerate plans, introduce scoring formulas, export PDF/CSV, add chart packages, upload data, schedule notifications, integrate Health Connect or wearables, run predictive analytics or machine learning, or use AI.

## Tests

```powershell
flutter test test\core\reporting_engine_test.dart test\features\reporting_ui_test.dart
```

Full validation still requires analyzer, full tests, and the Android debug APK build.
