enum DataIntegrityModule {
  water,
  sleep,
  steps,
  smoking,
  measurements,
  vitals,
  nutrition,
  workoutSessions,
  appearanceRoutines,
  recoveryEntries,
}

extension DataIntegrityModuleLabel on DataIntegrityModule {
  String get label => switch (this) {
    DataIntegrityModule.water => 'Water',
    DataIntegrityModule.sleep => 'Sleep',
    DataIntegrityModule.steps => 'Steps',
    DataIntegrityModule.smoking => 'Smoking',
    DataIntegrityModule.measurements => 'Measurements',
    DataIntegrityModule.vitals => 'Vitals',
    DataIntegrityModule.nutrition => 'Nutrition',
    DataIntegrityModule.workoutSessions => 'Workout sessions',
    DataIntegrityModule.appearanceRoutines => 'Appearance routines',
    DataIntegrityModule.recoveryEntries => 'Recovery entries',
  };
}

enum AuditAction { edit, delete, undoDelete }

enum AuditReason {
  userCorrection,
  duplicateEntry,
  invalidValue,
  accidentalEntry,
  dataCleanup,
}

enum IntegrityStatus { clean, issueFound, corrected, deleted, restored }

enum IntegrityIssueType {
  negativeValue,
  futureDate,
  duplicateEntry,
  conflictingMeasurement,
  invalidRange,
  impossibleValue,
}

final class CorrectionRequest {
  const CorrectionRequest({
    required this.module,
    required this.entityId,
    required this.changes,
    required this.reason,
    this.note,
    this.localUser = 'local-user',
  });

  final DataIntegrityModule module;
  final int entityId;
  final Map<String, Object?> changes;
  final AuditReason reason;
  final String? note;
  final String localUser;
}

final class CorrectionResult {
  const CorrectionResult({
    required this.status,
    required this.module,
    required this.entityId,
    required this.auditEntry,
    required this.recalculation,
    required this.oldValues,
    required this.newValues,
  });

  final IntegrityStatus status;
  final DataIntegrityModule module;
  final int entityId;
  final AuditEntry auditEntry;
  final RecalculationSummary recalculation;
  final Map<String, Object?> oldValues;
  final Map<String, Object?> newValues;
}

final class RecalculationSummary {
  const RecalculationSummary({
    required this.localDate,
    required this.components,
    required this.reason,
    required this.triggeredAt,
  });

  final String localDate;
  final List<String> components;
  final String reason;
  final DateTime triggeredAt;

  bool get hasAffectedComponents => components.isNotEmpty;
}

final class IntegrityCheck {
  const IntegrityCheck({
    required this.status,
    required this.issues,
    required this.checkedAt,
  });

  final IntegrityStatus status;
  final List<IntegrityIssue> issues;
  final DateTime checkedAt;
}

final class IntegrityIssue {
  const IntegrityIssue({
    required this.module,
    required this.entityId,
    required this.type,
    required this.message,
    this.localDate,
    this.field,
    this.value,
  });

  final DataIntegrityModule module;
  final int entityId;
  final IntegrityIssueType type;
  final String message;
  final String? localDate;
  final String? field;
  final Object? value;
}

final class HistoryEntry {
  const HistoryEntry({
    required this.module,
    required this.entityId,
    required this.localDate,
    required this.title,
    required this.category,
    required this.values,
    required this.searchText,
    this.updatedAt,
    this.deletedAt,
  });

  final DataIntegrityModule module;
  final int entityId;
  final String localDate;
  final String title;
  final String category;
  final Map<String, Object?> values;
  final String searchText;
  final String? updatedAt;
  final String? deletedAt;

  bool get isDeleted => deletedAt != null;
}

final class HistoryFilter {
  const HistoryFilter({
    this.startDate,
    this.endDate,
    this.category,
    this.keyword,
    this.offset = 0,
    this.limit = 50,
  });

  final String? startDate;
  final String? endDate;
  final DataIntegrityModule? category;
  final String? keyword;
  final int offset;
  final int limit;
}

final class AuditEntry {
  const AuditEntry({
    this.id,
    required this.action,
    required this.reason,
    required this.module,
    required this.entityId,
    required this.localUser,
    required this.oldValue,
    required this.newValue,
    required this.message,
    required this.timestamp,
    this.note,
  });

  final int? id;
  final AuditAction action;
  final AuditReason reason;
  final DataIntegrityModule module;
  final int entityId;
  final String localUser;
  final String oldValue;
  final String newValue;
  final String message;
  final DateTime timestamp;
  final String? note;
}
