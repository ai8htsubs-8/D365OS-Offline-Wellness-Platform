# Visualization Engine

Status: Authoritative
Date: 2026-07-08
Related: `ENGINE_RULES.md`, `Modules.md`, `docs/adr/ADR-0017-Visualization-Engine.md`

## Purpose

The Visualization Engine Foundation turns existing engine outputs into display-ready models and reusable Material 3 widgets. It is not the Reporting Engine and does not add chart packages, exports, PDF/CSV generation, cloud, analytics, AI, notification content, wearables, or Health Connect.

## Module Location

`lib/core/visualization/` contains:

- `models/visualization_models.dart`: immutable presentation models.
- `calculators/visualization_calculator.dart`: display-only clamping, percent labels, and score-to-severity mapping.
- `validators/visualization_validator.dart`: display input normalization.
- `services/visualization_engine_service.dart`: adapters from approved engine outputs to visualization models.
- `providers/visualization_providers.dart`: Riverpod service assembly.
- `widgets/visualization_widgets.dart`: reusable Material 3 display widgets.

## Models

The approved models are `VisualizationMetric`, `VisualizationCard`, `VisualizationGauge`, `VisualizationRing`, `VisualizationTrend`, `VisualizationTimelineItem`, `VisualizationHeatmapCell`, `VisualizationKpi`, `VisualizationSeverity`, and `VisualizationState`.

These models are display models only. They do not persist data, query SQLite, or own business scoring formulas.

## Service Contract

`VisualizationEngineService` consumes existing outputs from Transformation, Recovery, Discipline, Health, and Insights. It may clamp percentages and map display severity, but it must not recalculate engine scores or write to any repository.

## Widgets

Approved widgets are `KpiCard`, `ProgressRing`, `ScoreGauge`, `TrendSummaryCard`, `TimelinePreview`, `SeverityBadge`, `MetricTile`, and `InsightTile`.

Widgets are presentational. They accept visualization models and optional icons, use the existing theme tokens, and remain dark-theme friendly. They do not call repositories or engine services directly.

## Current Integration

Milestone 17 integrates the shared widgets into safe dashboard areas:

- Progress page Transformation score.
- Progress page Journey completion.
- Progress page Discipline score.
- Progress page Insights summary cards.
- Health page overall health summary.
- Recovery page score and readiness summary.

Existing page structure, providers, controllers, and local data flows remain unchanged.

## Restrictions

Visualization does not build full reports, PDF export, CSV export, notification content, wearable integration, Health Connect, cloud sync, AI, analytics, predictive analytics, or new scoring formulas.

## Tests

Visualization is covered by:

```powershell
flutter test test\core\visualization_engine_test.dart test\core\visualization_widgets_test.dart
```

Full milestone validation still requires analyzer, full tests, and debug APK build.
