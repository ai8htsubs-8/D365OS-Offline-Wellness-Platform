# Personalization Engine (Milestone 21)

`PersonalizationEngineService` derives deterministic decisions from the local profile. Planning filters newly generated tasks by enabled modules; nutrition rejects configured exclusions; exercise, notifications, Health Connect, and appearance consult the same profile boundary. Existing task/history rows are preserved, and repeated plan generation remains idempotent.

No AI, network recommendation, or remote profile service is used. Physical Health Connect permission remains explicit and optional.
