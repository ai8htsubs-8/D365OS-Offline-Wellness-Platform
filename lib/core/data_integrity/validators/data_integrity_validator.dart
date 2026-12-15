import '../models/data_integrity_models.dart';
import '../repositories/data_integrity_repository.dart';

final class DataIntegrityValidator {
  const DataIntegrityValidator();

  void correction({
    required DataIntegrityTableDefinition definition,
    required Map<String, Object?> currentValues,
    required Map<String, Object?> changes,
    required DateTime today,
  }) {
    if (changes.isEmpty) {
      throw ArgumentError('Correction requires at least one changed value');
    }
    for (final field in changes.keys) {
      if (!definition.editableColumns.contains(field)) {
        throw ArgumentError(
          '$field cannot be corrected for ${definition.title}',
        );
      }
    }
    final merged = Map<String, Object?>.from(currentValues)..addAll(changes);
    _validateRow(definition, merged, today, throwOnIssue: true);
  }

  List<IntegrityIssue> issuesForRow({
    required DataIntegrityTableDefinition definition,
    required Map<String, Object?> row,
    required DateTime today,
  }) {
    return _validateRow(definition, row, today, throwOnIssue: false);
  }

  IntegrityIssue duplicateIssue({
    required DataIntegrityTableDefinition definition,
    required Map<String, Object?> row,
  }) {
    return IntegrityIssue(
      module: definition.module,
      entityId: _id(row),
      type: IntegrityIssueType.duplicateEntry,
      localDate: row[definition.dateColumn]?.toString(),
      message: 'Duplicate ${definition.title.toLowerCase()} detected.',
    );
  }

  IntegrityIssue conflictingMeasurementIssue(Map<String, Object?> row) {
    return IntegrityIssue(
      module: DataIntegrityModule.measurements,
      entityId: _id(row),
      type: IntegrityIssueType.conflictingMeasurement,
      localDate: row['measurement_date']?.toString(),
      message: 'Conflicting body measurements exist for this date.',
    );
  }

  List<IntegrityIssue> _validateRow(
    DataIntegrityTableDefinition definition,
    Map<String, Object?> row,
    DateTime today, {
    required bool throwOnIssue,
  }) {
    final issues = <IntegrityIssue>[];
    final localDate = row[definition.dateColumn]?.toString();
    if (localDate != null && _isAfterToday(localDate, today)) {
      issues.add(
        IntegrityIssue(
          module: definition.module,
          entityId: _id(row),
          type: IntegrityIssueType.futureDate,
          field: definition.dateColumn,
          value: localDate,
          localDate: localDate,
          message: '${definition.title} is dated in the future.',
        ),
      );
    }
    for (final entry in definition.numericRanges.entries) {
      final value = row[entry.key];
      if (value == null) continue;
      if (value is! num) {
        issues.add(
          IntegrityIssue(
            module: definition.module,
            entityId: _id(row),
            type: IntegrityIssueType.invalidRange,
            field: entry.key,
            value: value,
            localDate: localDate,
            message: '${entry.key} must be numeric.',
          ),
        );
        continue;
      }
      if (value < 0) {
        issues.add(
          IntegrityIssue(
            module: definition.module,
            entityId: _id(row),
            type: IntegrityIssueType.negativeValue,
            field: entry.key,
            value: value,
            localDate: localDate,
            message: '${entry.key} cannot be negative.',
          ),
        );
      }
      if (value < entry.value.min || value > entry.value.max) {
        issues.add(
          IntegrityIssue(
            module: definition.module,
            entityId: _id(row),
            type: entry.value.impossibleMessage == null
                ? IntegrityIssueType.invalidRange
                : IntegrityIssueType.impossibleValue,
            field: entry.key,
            value: value,
            localDate: localDate,
            message:
                entry.value.impossibleMessage ??
                '${entry.key} is outside the valid range.',
          ),
        );
      }
    }
    if (throwOnIssue && issues.isNotEmpty) {
      throw ArgumentError(issues.first.message);
    }
    return issues;
  }

  bool _isAfterToday(String localDate, DateTime today) {
    final parts = localDate
        .split('-')
        .map(int.tryParse)
        .toList(growable: false);
    if (parts.length != 3 || parts.any((part) => part == null)) {
      return false;
    }
    final value = DateTime.utc(parts[0]!, parts[1]!, parts[2]!);
    final current = DateTime.utc(today.year, today.month, today.day);
    return value.isAfter(current);
  }

  int _id(Map<String, Object?> row) => ((row['id'] as num?) ?? 0).toInt();
}
