import '../models/data_integrity_models.dart';
import '../recalculation/data_integrity_recalculation.dart';
import '../repositories/data_integrity_repository.dart';
import '../validators/data_integrity_validator.dart';

typedef DataIntegrityClock = DateTime Function();

final class DataIntegrityService {
  const DataIntegrityService({
    required this.repository,
    required this.recalculationCoordinator,
    this.validator = const DataIntegrityValidator(),
    this.clock = DateTime.now,
  });

  final DataIntegrityRepository repository;
  final DataIntegrityRecalculationCoordinator recalculationCoordinator;
  final DataIntegrityValidator validator;
  final DataIntegrityClock clock;

  Future<List<HistoryEntry>> loadHistory({HistoryFilter? filter}) {
    return repository.loadHistory(filter: filter);
  }

  Future<List<AuditEntry>> loadAudit() {
    return repository.loadAudit();
  }

  Future<CorrectionResult> correctEntry(CorrectionRequest request) async {
    final definition = repository.definitionFor(request.module);
    final current = await repository.getRow(request.module, request.entityId);
    if (current == null) {
      throw ArgumentError('${definition.title} not found');
    }
    validator.correction(
      definition: definition,
      currentValues: current,
      changes: request.changes,
      today: clock().toUtc(),
    );
    final updated = await repository.updateRow(
      request.module,
      request.entityId,
      request.changes,
    );
    final audit = await repository.createAuditEntry(
      action: AuditAction.edit,
      reason: request.reason,
      module: request.module,
      entityId: request.entityId,
      localUser: request.localUser,
      oldValues: current,
      newValues: updated,
      message: 'Edited ${definition.title.toLowerCase()}',
      note: request.note,
    );
    final recalculation = await _recalculate(
      module: request.module,
      row: updated,
      reason: 'edit',
    );
    return CorrectionResult(
      status: IntegrityStatus.corrected,
      module: request.module,
      entityId: request.entityId,
      auditEntry: audit,
      recalculation: recalculation,
      oldValues: current,
      newValues: updated,
    );
  }

  Future<CorrectionResult> deleteEntry({
    required DataIntegrityModule module,
    required int entityId,
    required AuditReason reason,
    required String localUser,
    String? note,
  }) async {
    final definition = repository.definitionFor(module);
    final current = await repository.getRow(module, entityId);
    if (current == null) {
      throw ArgumentError('${definition.title} not found');
    }
    final deleted = await repository.deleteRow(module, entityId);
    final audit = await repository.createAuditEntry(
      action: AuditAction.delete,
      reason: reason,
      module: module,
      entityId: entityId,
      localUser: localUser,
      oldValues: current,
      newValues: deleted,
      message: 'Deleted ${definition.title.toLowerCase()}',
      note: note,
    );
    final recalculation = await _recalculate(
      module: module,
      row: deleted,
      reason: 'delete',
    );
    return CorrectionResult(
      status: IntegrityStatus.deleted,
      module: module,
      entityId: entityId,
      auditEntry: audit,
      recalculation: recalculation,
      oldValues: current,
      newValues: deleted,
    );
  }

  Future<CorrectionResult> undoDelete({
    required DataIntegrityModule module,
    required int entityId,
    required AuditReason reason,
    required String localUser,
    String? note,
  }) async {
    final definition = repository.definitionFor(module);
    final current = await repository.getRow(module, entityId);
    if (current == null) {
      throw ArgumentError('${definition.title} not found');
    }
    final restored = await repository.undoDeleteRow(module, entityId);
    final audit = await repository.createAuditEntry(
      action: AuditAction.undoDelete,
      reason: reason,
      module: module,
      entityId: entityId,
      localUser: localUser,
      oldValues: current,
      newValues: restored,
      message: 'Restored ${definition.title.toLowerCase()}',
      note: note,
    );
    final recalculation = await _recalculate(
      module: module,
      row: restored,
      reason: 'undo_delete',
    );
    return CorrectionResult(
      status: IntegrityStatus.restored,
      module: module,
      entityId: entityId,
      auditEntry: audit,
      recalculation: recalculation,
      oldValues: current,
      newValues: restored,
    );
  }

  Future<IntegrityCheck> runIntegrityCheck({DateTime? today}) async {
    final now = (today ?? clock()).toUtc();
    final issues = <IntegrityIssue>[];
    for (final definition in DataIntegrityRepository.definitions) {
      final rows = await repository.rowsForDefinition(definition);
      for (final row in rows) {
        issues.addAll(
          validator.issuesForRow(definition: definition, row: row, today: now),
        );
      }
      issues.addAll(_duplicateIssues(definition, rows));
    }
    issues.addAll(await _conflictingMeasurementIssues());
    return IntegrityCheck(
      status: issues.isEmpty
          ? IntegrityStatus.clean
          : IntegrityStatus.issueFound,
      issues: List<IntegrityIssue>.unmodifiable(issues),
      checkedAt: now,
    );
  }

  Future<RecalculationSummary> _recalculate({
    required DataIntegrityModule module,
    required Map<String, Object?> row,
    required String reason,
  }) {
    final definition = repository.definitionFor(module);
    return recalculationCoordinator.recalculate(
      module: module,
      localDate: row[definition.dateColumn]?.toString() ?? _localDate(clock()),
      reason: reason,
      triggeredAt: clock().toUtc(),
    );
  }

  List<IntegrityIssue> _duplicateIssues(
    DataIntegrityTableDefinition definition,
    List<Map<String, Object?>> rows,
  ) {
    if (definition.duplicateColumns.isEmpty) return const <IntegrityIssue>[];
    final groups = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      if (row['deleted_at'] != null) continue;
      final key = definition.duplicateColumns
          .map((column) => row[column]?.toString() ?? '')
          .join('|');
      groups.putIfAbsent(key, () => <Map<String, Object?>>[]).add(row);
    }
    final issues = <IntegrityIssue>[];
    for (final rows in groups.values) {
      if (rows.length <= 1) continue;
      for (final row in rows.skip(1)) {
        issues.add(validator.duplicateIssue(definition: definition, row: row));
      }
    }
    return issues;
  }

  Future<List<IntegrityIssue>> _conflictingMeasurementIssues() async {
    final definition = repository.definitionFor(
      DataIntegrityModule.measurements,
    );
    final rows = await repository.rowsForDefinition(definition);
    final groups = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      final date = row['measurement_date']?.toString();
      if (date == null) continue;
      groups.putIfAbsent(date, () => <Map<String, Object?>>[]).add(row);
    }
    final issues = <IntegrityIssue>[];
    for (final rows in groups.values) {
      if (rows.length <= 1) continue;
      final weights = rows
          .map((row) => (row['weight_kg'] as num?)?.toDouble())
          .whereType<double>()
          .toList();
      final waists = rows
          .map((row) => (row['waist_in'] as num?)?.toDouble())
          .whereType<double>()
          .toList();
      final weightConflict =
          weights.isNotEmpty &&
          (weights.reduce((a, b) => a > b ? a : b) -
                      weights.reduce((a, b) => a < b ? a : b))
                  .abs() >
              5;
      final waistConflict =
          waists.isNotEmpty &&
          (waists.reduce((a, b) => a > b ? a : b) -
                      waists.reduce((a, b) => a < b ? a : b))
                  .abs() >
              4;
      if (weightConflict || waistConflict) {
        issues.add(validator.conflictingMeasurementIssue(rows.last));
      }
    }
    return issues;
  }

  String _localDate(DateTime value) {
    final utc = value.toUtc();
    return '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';
  }
}
