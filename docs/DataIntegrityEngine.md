# Data Integrity Engine

Milestone: 16

Status: Implemented

## Purpose

The Data Integrity Engine guarantees that approved local manual entries can be reviewed, corrected, deleted, audited, and recalculated without adding reports, charts, cloud, AI, smartwatch, Health Connect, or notification behavior.

## Scope

The engine supports review, edit, delete, undo delete where soft delete exists, audit logging, integrity validation, and affected-engine recalculation planning for:

- Water
- Sleep
- Steps
- Smoking
- Measurements
- Vitals
- Nutrition
- Workout sessions
- Appearance routines
- Recovery entries

## Architecture

```text
Health Engine
  -> Exercise Engine
  -> Nutrition Engine
  -> Appearance Engine
  -> Recovery Engine
  -> Discipline Engine
  -> Transformation Engine
  -> Insights Engine
  -> Data Integrity Engine
```

`lib/core/data_integrity` contains:

- `models/`: immutable audit, correction, recalculation, history, and issue models.
- `repositories/`: generic SQLite review/edit/delete/audit access for approved existing tables.
- `validators/`: deterministic correction and integrity rules.
- `recalculation/`: affected-component recalculation planning.
- `services/`: `DataIntegrityService` orchestration.
- `providers/`: Riverpod providers for review UI and recalculation invalidation.

## Workflows

Edits validate requested fields and ranges, persist the corrected row, write an audit record to `audit_logs`, and trigger recalculation for affected components only.

Deletes use soft delete for tables with `deleted_at`. Other approved tables follow the existing repository strategy and create audit records before dependent outputs refresh.

Undo delete is available only for soft-delete tables.

## Audit

Audit entries are written to the existing `audit_logs` table with `event_type` values prefixed by `data_integrity`. Metadata records action, reason, module, local user, old value, new value, and note.

## Validation

The engine detects negative values, future dates, duplicate entries, conflicting measurements, invalid ranges, and impossible values through deterministic local rules.

## UI

The dashboard shell includes a Review tab backed by Data Integrity providers. It renders History, Corrections, Audit, Recently Updated, and Integrity Issues sections. Widgets call providers/services and never query SQLite directly.

## Restrictions

The Data Integrity Engine must not add reports, charts, notifications, smartwatch behavior, Health Connect, cloud sync, analytics, predictive analytics, machine learning, OCR, barcode scanning, image analysis, or AI behavior.
