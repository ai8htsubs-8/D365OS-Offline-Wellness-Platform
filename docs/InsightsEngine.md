# Insights Engine

Status: Approved Milestone 15
Date: 2026-07-08
Related: `docs/adr/ADR-0014-Insights-Engine.md`, `docs/ENGINE_RULES.md`, `docs/Architecture.md`

## Purpose

The Insights Engine is the deterministic analysis layer for D365OS. It reads current and historical outputs from approved local engines, detects patterns, and explains those patterns through local templates.

Insights never modifies upstream engine data, never regenerates plans, never calls cloud services, and never generates AI responses. Its only write is its own daily `insight_snapshots` row.

## Inputs

The engine may read:

- Discipline snapshots and consistency/streak data.
- Health summaries from local manual logs.
- Workout session history.
- Nutrition log history for deterministic nutrition trend signals.
- Appearance snapshots.
- Recovery snapshots.
- Transformation snapshots.

## Outputs

The engine creates immutable daily `InsightSnapshot` values containing:

- `Insight` entries.
- `InsightPattern` detections.
- `InsightSummary` for 7-day and 30-day trend context.
- `InsightWarning` entries.
- `InsightRecommendation` entries.

## Pattern Rules

Approved deterministic patterns include:

- Discipline declining for three consecutive days.
- Hydration below target for five consecutive days.
- Recovery improving or consistently low.
- Smoking increasing.
- Workout adherence improving.
- Nutrition improving.
- Appearance routines missed.
- Sleep declining.
- Transformation plateau.
- Journey consistency improving.
- No movement trend.

## Persistence

Migration V8 creates `insight_snapshots` with indexes for date, category, and severity. Snapshots are upserted by local date.

## UI

The Progress page displays Latest Insights, Top Recommendations, Trend Summary, and Warnings. The UI uses `insightsDashboardProvider` and does not query SQLite directly.

## Boundaries

The Insights Engine does not build charts, reports, notifications, Health Connect, wearable integration, cloud sync, analytics, predictive analytics, machine learning, or AI behavior.
