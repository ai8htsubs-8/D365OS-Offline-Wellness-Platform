import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../database/models/audit_log_model.dart';
import '../../database/models/model_helpers.dart';
import '../models/data_integrity_models.dart';

final class DataIntegrityTableDefinition {
  const DataIntegrityTableDefinition({
    required this.module,
    required this.tableName,
    required this.dateColumn,
    required this.title,
    required this.editableColumns,
    required this.searchableColumns,
    required this.numericRanges,
    this.duplicateColumns = const <String>{},
    this.hasSoftDelete = false,
  });

  final DataIntegrityModule module;
  final String tableName;
  final String dateColumn;
  final String title;
  final Set<String> editableColumns;
  final Set<String> searchableColumns;
  final Map<String, DataIntegrityRange> numericRanges;
  final Set<String> duplicateColumns;
  final bool hasSoftDelete;
}

final class DataIntegrityRange {
  const DataIntegrityRange({
    required this.min,
    required this.max,
    this.impossibleMessage,
  });

  final num min;
  final num max;
  final String? impossibleMessage;
}

final class DataIntegrityRepository {
  const DataIntegrityRepository(this.db);

  final Database db;

  static const List<DataIntegrityTableDefinition>
  definitions = <DataIntegrityTableDefinition>[
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.water,
      tableName: 'water_logs',
      dateColumn: 'log_date',
      title: 'Water entry',
      editableColumns: <String>{'log_date', 'amount_ml', 'logged_at'},
      searchableColumns: <String>{'amount_ml', 'logged_at'},
      duplicateColumns: <String>{'log_date', 'amount_ml', 'logged_at'},
      numericRanges: <String, DataIntegrityRange>{
        'amount_ml': DataIntegrityRange(min: 1, max: 5000),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.sleep,
      tableName: 'sleep_logs',
      dateColumn: 'sleep_date',
      title: 'Sleep entry',
      editableColumns: <String>{
        'sleep_date',
        'sleep_start',
        'sleep_end',
        'duration_minutes',
        'sleep_quality',
        'notes',
      },
      searchableColumns: <String>{'duration_minutes', 'sleep_quality', 'notes'},
      duplicateColumns: <String>{
        'sleep_date',
        'duration_minutes',
        'sleep_quality',
      },
      numericRanges: <String, DataIntegrityRange>{
        'duration_minutes': DataIntegrityRange(min: 1, max: 1440),
        'sleep_quality': DataIntegrityRange(min: 1, max: 4),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.steps,
      tableName: 'step_logs',
      dateColumn: 'log_date',
      title: 'Step entry',
      editableColumns: <String>{
        'log_date',
        'steps',
        'distance_km',
        'calories_burned',
        'source',
      },
      searchableColumns: <String>{'steps', 'distance_km', 'calories_burned'},
      duplicateColumns: <String>{'log_date', 'steps', 'distance_km'},
      numericRanges: <String, DataIntegrityRange>{
        'steps': DataIntegrityRange(min: 0, max: 100000),
        'distance_km': DataIntegrityRange(min: 0, max: 150),
        'calories_burned': DataIntegrityRange(min: 0, max: 10000),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.smoking,
      tableName: 'smoking_logs',
      dateColumn: 'log_date',
      title: 'Smoking entry',
      editableColumns: <String>{
        'log_date',
        'cigarette_count',
        'craving_level',
        'trigger_notes',
      },
      searchableColumns: <String>{
        'cigarette_count',
        'craving_level',
        'trigger_notes',
      },
      duplicateColumns: <String>{
        'log_date',
        'cigarette_count',
        'trigger_notes',
      },
      numericRanges: <String, DataIntegrityRange>{
        'cigarette_count': DataIntegrityRange(min: 0, max: 100),
        'craving_level': DataIntegrityRange(min: 1, max: 10),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.measurements,
      tableName: 'body_measurements',
      dateColumn: 'measurement_date',
      title: 'Body measurement',
      editableColumns: <String>{
        'measurement_date',
        'weight_kg',
        'waist_in',
        'chest_in',
        'biceps_in',
        'neck_in',
        'body_fat_percent',
        'notes',
      },
      searchableColumns: <String>{
        'weight_kg',
        'waist_in',
        'chest_in',
        'biceps_in',
        'neck_in',
        'body_fat_percent',
        'notes',
      },
      duplicateColumns: <String>{'measurement_date', 'weight_kg', 'waist_in'},
      numericRanges: <String, DataIntegrityRange>{
        'weight_kg': DataIntegrityRange(min: 20, max: 300),
        'waist_in': DataIntegrityRange(min: 10, max: 80),
        'chest_in': DataIntegrityRange(min: 20, max: 80),
        'biceps_in': DataIntegrityRange(min: 5, max: 40),
        'neck_in': DataIntegrityRange(min: 5, max: 30),
        'body_fat_percent': DataIntegrityRange(min: 1, max: 70),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.vitals,
      tableName: 'health_readings',
      dateColumn: 'reading_date',
      title: 'Vital entry',
      editableColumns: <String>{
        'reading_date',
        'reading_time',
        'metric_type',
        'metric_value',
        'metric_unit',
        'source',
        'notes',
      },
      searchableColumns: <String>{
        'metric_type',
        'metric_value',
        'metric_unit',
        'notes',
      },
      duplicateColumns: <String>{'reading_date', 'metric_type', 'metric_value'},
      numericRanges: <String, DataIntegrityRange>{
        'metric_value': DataIntegrityRange(min: 0, max: 500),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.nutrition,
      tableName: 'nutrition_logs',
      dateColumn: 'log_date',
      title: 'Nutrition entry',
      editableColumns: <String>{
        'log_date',
        'meal_type',
        'food_name',
        'quantity',
        'quantity_unit',
        'calories',
        'protein_g',
        'carbs_g',
        'fat_g',
        'notes',
      },
      searchableColumns: <String>{
        'meal_type',
        'food_name',
        'quantity_unit',
        'notes',
      },
      duplicateColumns: <String>{
        'log_date',
        'meal_type',
        'food_name',
        'quantity',
      },
      hasSoftDelete: true,
      numericRanges: <String, DataIntegrityRange>{
        'quantity': DataIntegrityRange(min: 0.01, max: 10000),
        'calories': DataIntegrityRange(min: 0, max: 10000),
        'protein_g': DataIntegrityRange(min: 0, max: 1000),
        'carbs_g': DataIntegrityRange(min: 0, max: 1000),
        'fat_g': DataIntegrityRange(min: 0, max: 1000),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.workoutSessions,
      tableName: 'workout_sessions',
      dateColumn: 'session_date',
      title: 'Workout session',
      editableColumns: <String>{
        'session_date',
        'workout_type',
        'duration_minutes',
        'intensity',
        'calories_burned',
        'status',
        'notes',
      },
      searchableColumns: <String>{
        'workout_type',
        'intensity',
        'status',
        'notes',
      },
      duplicateColumns: <String>{'session_date', 'workout_type', 'status'},
      hasSoftDelete: true,
      numericRanges: <String, DataIntegrityRange>{
        'duration_minutes': DataIntegrityRange(min: 1, max: 600),
        'calories_burned': DataIntegrityRange(min: 0, max: 5000),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.appearanceRoutines,
      tableName: 'appearance_routine_logs',
      dateColumn: 'log_date',
      title: 'Appearance routine',
      editableColumns: <String>{
        'log_date',
        'category',
        'action',
        'completed',
        'notes',
      },
      searchableColumns: <String>{'category', 'action', 'notes'},
      duplicateColumns: <String>{'log_date', 'category', 'action'},
      numericRanges: <String, DataIntegrityRange>{
        'completed': DataIntegrityRange(min: 0, max: 1),
      },
    ),
    DataIntegrityTableDefinition(
      module: DataIntegrityModule.recoveryEntries,
      tableName: 'recovery_snapshots',
      dateColumn: 'snapshot_date',
      title: 'Recovery entry',
      editableColumns: <String>{
        'snapshot_date',
        'overall_score',
        'readiness_score',
        'risk_score',
        'consistency_score',
        'momentum_score',
        'status',
        'category',
        'next_recovery_action',
      },
      searchableColumns: <String>{'status', 'category', 'next_recovery_action'},
      duplicateColumns: <String>{'snapshot_date'},
      numericRanges: <String, DataIntegrityRange>{
        'overall_score': DataIntegrityRange(min: 0, max: 100),
        'readiness_score': DataIntegrityRange(min: 0, max: 100),
        'risk_score': DataIntegrityRange(min: 0, max: 100),
        'consistency_score': DataIntegrityRange(min: 0, max: 100),
        'momentum_score': DataIntegrityRange(min: 0, max: 100),
      },
    ),
  ];

  DataIntegrityTableDefinition definitionFor(DataIntegrityModule module) {
    return definitions.singleWhere((definition) => definition.module == module);
  }

  Future<Map<String, Object?>?> getRow(
    DataIntegrityModule module,
    int entityId,
  ) {
    final definition = definitionFor(module);
    return _getRow(definition, entityId);
  }

  Future<List<HistoryEntry>> loadHistory({HistoryFilter? filter}) async {
    final rows = <HistoryEntry>[];
    final definitionsToRead = definitions.where(
      (definition) =>
          filter?.category == null || filter!.category == definition.module,
    );
    for (final definition in definitionsToRead) {
      final where = <String>[];
      final args = <Object?>[];
      if (filter?.startDate != null) {
        where.add('${definition.dateColumn} >= ?');
        args.add(filter!.startDate);
      }
      if (filter?.endDate != null) {
        where.add('${definition.dateColumn} <= ?');
        args.add(filter!.endDate);
      }
      final tableRows = await db.query(
        definition.tableName,
        where: where.isEmpty ? null : where.join(' AND '),
        whereArgs: args.isEmpty ? null : args,
        orderBy: '${definition.dateColumn} DESC, id DESC',
      );
      rows.addAll(tableRows.map((row) => _historyEntry(definition, row)));
    }
    final keyword = filter?.keyword?.trim().toLowerCase();
    final filtered = keyword == null || keyword.isEmpty
        ? rows
        : rows
              .where(
                (entry) => entry.searchText.toLowerCase().contains(keyword),
              )
              .toList();
    filtered.sort((left, right) {
      final date = right.localDate.compareTo(left.localDate);
      if (date != 0) return date;
      final updated = (right.updatedAt ?? '').compareTo(left.updatedAt ?? '');
      if (updated != 0) return updated;
      return right.entityId.compareTo(left.entityId);
    });
    final start = (filter?.offset ?? 0).clamp(0, filtered.length);
    final end = (start + (filter?.limit ?? 50)).clamp(start, filtered.length);
    return List<HistoryEntry>.unmodifiable(filtered.sublist(start, end));
  }

  Future<Map<String, Object?>> updateRow(
    DataIntegrityModule module,
    int entityId,
    Map<String, Object?> changes,
  ) async {
    final definition = definitionFor(module);
    final values = Map<String, Object?>.from(changes);
    if (await _hasColumn(definition.tableName, 'updated_at')) {
      values['updated_at'] = utcNowIso();
    }
    await db.update(
      definition.tableName,
      values,
      where: 'id = ?',
      whereArgs: <Object?>[entityId],
    );
    return (await _getRow(definition, entityId))!;
  }

  Future<Map<String, Object?>> deleteRow(
    DataIntegrityModule module,
    int entityId,
  ) async {
    final definition = definitionFor(module);
    final existing = await _getRow(definition, entityId);
    if (existing == null) {
      throw ArgumentError('${definition.title} not found');
    }
    if (definition.hasSoftDelete &&
        await _hasColumn(definition.tableName, 'deleted_at')) {
      final values = <String, Object?>{'deleted_at': utcNowIso()};
      if (await _hasColumn(definition.tableName, 'updated_at')) {
        values['updated_at'] = utcNowIso();
      }
      await db.update(
        definition.tableName,
        values,
        where: 'id = ?',
        whereArgs: <Object?>[entityId],
      );
      return (await _getRow(definition, entityId))!;
    }
    await db.delete(
      definition.tableName,
      where: 'id = ?',
      whereArgs: <Object?>[entityId],
    );
    return existing;
  }

  Future<Map<String, Object?>> undoDeleteRow(
    DataIntegrityModule module,
    int entityId,
  ) async {
    final definition = definitionFor(module);
    if (!definition.hasSoftDelete ||
        !await _hasColumn(definition.tableName, 'deleted_at')) {
      throw ArgumentError('${definition.title} does not support undo delete');
    }
    final existing = await _getRow(definition, entityId);
    if (existing == null) {
      throw ArgumentError('${definition.title} not found');
    }
    final values = <String, Object?>{'deleted_at': null};
    if (await _hasColumn(definition.tableName, 'updated_at')) {
      values['updated_at'] = utcNowIso();
    }
    await db.update(
      definition.tableName,
      values,
      where: 'id = ?',
      whereArgs: <Object?>[entityId],
    );
    return (await _getRow(definition, entityId))!;
  }

  Future<AuditEntry> createAuditEntry({
    required AuditAction action,
    required AuditReason reason,
    required DataIntegrityModule module,
    required int entityId,
    required String localUser,
    required Map<String, Object?> oldValues,
    required Map<String, Object?> newValues,
    required String message,
    String? note,
  }) async {
    final metadata = <String, Object?>{
      'action': action.name,
      'reason': reason.name,
      'module': module.name,
      'localUser': localUser,
      'oldValue': jsonEncode(oldValues),
      'newValue': jsonEncode(newValues),
      'note': note,
    };
    final model = AuditLogModel.create(
      eventType: 'data_integrity.${action.name}',
      entityType: definitionFor(module).tableName,
      entityId: entityId,
      message: message,
      metadataJson: jsonEncode(metadata),
    );
    final id = await db.insert('audit_logs', model.toMap()..remove('id'));
    final rows = await db.query(
      'audit_logs',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    return _auditEntry(AuditLogModel.fromMap(rows.single));
  }

  Future<List<AuditEntry>> loadAudit() async {
    final rows = await db.query(
      'audit_logs',
      where: 'event_type LIKE ?',
      whereArgs: const <Object?>['data_integrity.%'],
      orderBy: 'created_at ASC, id ASC',
    );
    return rows
        .map(AuditLogModel.fromMap)
        .map(_auditEntry)
        .toList(growable: false);
  }

  Future<List<Map<String, Object?>>> rowsForDefinition(
    DataIntegrityTableDefinition definition,
  ) {
    return db.query(
      definition.tableName,
      orderBy: '${definition.dateColumn} ASC, id ASC',
    );
  }

  Future<Map<String, Object?>?> _getRow(
    DataIntegrityTableDefinition definition,
    int entityId,
  ) async {
    final rows = await db.query(
      definition.tableName,
      where: 'id = ?',
      whereArgs: <Object?>[entityId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single;
  }

  Future<bool> _hasColumn(String tableName, String columnName) async {
    final rows = await db.rawQuery('PRAGMA table_info($tableName)');
    return rows.any((row) => row['name'] == columnName);
  }

  HistoryEntry _historyEntry(
    DataIntegrityTableDefinition definition,
    Map<String, Object?> row,
  ) {
    final values = Map<String, Object?>.from(row);
    final id = (row['id'] as num).toInt();
    final date = row[definition.dateColumn]?.toString() ?? '';
    final searchableValues = <String>[
      definition.module.label,
      definition.title,
      for (final column in definition.searchableColumns)
        if (row[column] != null) '${row[column]}',
    ];
    return HistoryEntry(
      module: definition.module,
      entityId: id,
      localDate: date,
      title: _entryTitle(definition, row),
      category: definition.module.label,
      values: values,
      searchText: searchableValues.join(' ').toLowerCase(),
      updatedAt: row['updated_at']?.toString(),
      deletedAt: row['deleted_at']?.toString(),
    );
  }

  String _entryTitle(
    DataIntegrityTableDefinition definition,
    Map<String, Object?> row,
  ) {
    return switch (definition.module) {
      DataIntegrityModule.water => '${row['amount_ml']} ml water',
      DataIntegrityModule.sleep => '${row['duration_minutes']} min sleep',
      DataIntegrityModule.steps => '${row['steps']} steps',
      DataIntegrityModule.smoking => '${row['cigarette_count']} cigarettes',
      DataIntegrityModule.measurements => 'Body measurement',
      DataIntegrityModule.vitals => '${row['metric_type']} vital',
      DataIntegrityModule.nutrition => '${row['food_name']}',
      DataIntegrityModule.workoutSessions => '${row['workout_type']} workout',
      DataIntegrityModule.appearanceRoutines =>
        '${row['category']} ${row['action']}',
      DataIntegrityModule.recoveryEntries => 'Recovery ${row['status']}',
    };
  }

  AuditEntry _auditEntry(AuditLogModel model) {
    final metadata = model.metadataJson == null
        ? <String, Object?>{}
        : jsonDecode(model.metadataJson!) as Map<String, Object?>;
    return AuditEntry(
      id: model.id,
      action: _enumByName(
        AuditAction.values,
        metadata['action']?.toString(),
        AuditAction.edit,
      ),
      reason: _enumByName(
        AuditReason.values,
        metadata['reason']?.toString(),
        AuditReason.userCorrection,
      ),
      module: _enumByName(
        DataIntegrityModule.values,
        metadata['module']?.toString(),
        DataIntegrityModule.water,
      ),
      entityId: model.entityId ?? 0,
      localUser: metadata['localUser']?.toString() ?? 'local-user',
      oldValue: metadata['oldValue']?.toString() ?? '{}',
      newValue: metadata['newValue']?.toString() ?? '{}',
      message: model.message,
      timestamp: DateTime.tryParse(model.createdAt) ?? DateTime.utc(1970),
      note: metadata['note']?.toString(),
    );
  }

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
