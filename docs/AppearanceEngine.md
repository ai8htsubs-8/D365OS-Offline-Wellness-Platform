# Appearance Engine

## Status

Implemented in Milestone 13.

## Purpose

The Appearance Engine manages visible transformation routines and metadata-only appearance progress tracking. It is not a generic grooming checklist and does not perform medical diagnosis, image analysis, face recognition, cloud sync, reports, charts, smartwatch behavior, or advisory AI.

## Scope

Approved categories:

- Beard
- Buzz Cut
- Scalp
- Skin
- Face
- Teeth
- Hands
- Feet
- Fragrance
- Clothing foundation
- Confidence foundation

The engine supports beard trim, line-up, wash, oil, brush, beard scoring, 1-guard buzz cut schedule, scalp care, skin care, progress photo metadata, deterministic warnings, deterministic recommendations, and Appearance score.

## Storage

Migration V6 adds:

- `appearance_routine_logs`
- `appearance_snapshots`

Progress photos continue to use the existing `progress_photos` table. Appearance stores only local file paths and metadata: local date, photo type, path, notes, timestamps, and deletion state. The app does not inspect, upload, transform, classify, or analyze images.

## Integration

The approved chain is:

```text
Knowledge Engine -> Planning Engine -> Transformation Engine -> Execution UI
```

Appearance exposes planning tasks without regenerating plans. Transformation consumes Appearance score, warnings, and recommendations when the `AppearanceEngineService` is injected. The dashboard shell exposes an Appearance tab sourced through Riverpod providers.

## Scoring

`AppearanceScore` includes:

- Overall appearance score
- Routine completion
- Consistency
- Progress photo compliance
- Buzz cut schedule score
- Beard score
- Skin routine completion
- Scalp routine completion

Scores are deterministic and local. They are intended for self-tracking, not medical or cosmetic diagnosis.

## Boundaries

The Appearance Engine must not add image analysis, AI, face recognition, cloud sync, charts, reports, smartwatch integration, Health Connect behavior, medical diagnosis, or surgical planning. Buzz cut support is limited to 1-guard maintenance and scalp care.
