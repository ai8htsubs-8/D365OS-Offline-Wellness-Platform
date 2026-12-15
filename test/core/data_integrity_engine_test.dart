import 'package:d365_ritual_os/core/data_integrity/data_integrity.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/models/model_helpers.dart';
import 'package:d365_ritual_os/core/database/schema/database_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late sqflite.Database db;
  late DataIntegrityService service;
  late int recalculationCalls;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    db = database.requireOpenDatabase();
    recalculationCalls = 0;
    service = DataIntegrityService(
      repository: DataIntegrityRepository(db),
      recalculationCoordinator: DataIntegrityRecalculationCoordinator(
        onRecalculate: (summary) async {
          recalculationCalls++;
        },
      ),
      clock: () => DateTime.utc(2026, 7, 8, 12),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('database stays on existing schema version', () {
    expect(D365DatabaseSchema.version, 10);
  });

  test(
    'edits an entry, logs audit, and recalculates affected engines',
    () async {
      final id = await db.insert('water_logs', <String, Object?>{
        'log_date': '2026-07-08',
        'amount_ml': 250,
        'logged_at': '2026-07-08T07:00:00.000Z',
        'created_at': utcNowIso(),
        'updated_at': utcNowIso(),
      });

      final result = await service.correctEntry(
        CorrectionRequest(
          module: DataIntegrityModule.water,
          entityId: id,
          changes: const <String, Object?>{'amount_ml': 500},
          reason: AuditReason.userCorrection,
          note: 'Corrected bottle size.',
          localUser: 'local-user',
        ),
      );

      final rows = await db.query(
        'water_logs',
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      final audits = await service.loadAudit();

      expect(result.status, IntegrityStatus.corrected);
      expect(rows.single['amount_ml'], 500);
      expect(audits.single.action, AuditAction.edit);
      expect(audits.single.oldValue, contains('"amount_ml":250'));
      expect(audits.single.newValue, contains('"amount_ml":500'));
      expect(result.recalculation.components, contains('Health'));
      expect(result.recalculation.components, contains('Insights'));
      expect(recalculationCalls, 1);
    },
  );

  test('soft deletes and restores supported rows with audit history', () async {
    final id = await db.insert('nutrition_logs', <String, Object?>{
      'log_date': '2026-07-08',
      'meal_type': 'breakfast',
      'food_name': 'Eggs',
      'quantity': 2,
      'quantity_unit': 'serving',
      'calories': 250,
      'protein_g': 18,
      'carbs_g': 2,
      'fat_g': 12,
      'created_at': utcNowIso(),
      'updated_at': utcNowIso(),
      'deleted_at': null,
    });

    final deleted = await service.deleteEntry(
      module: DataIntegrityModule.nutrition,
      entityId: id,
      reason: AuditReason.duplicateEntry,
      note: 'Duplicate breakfast.',
      localUser: 'local-user',
    );
    final afterDelete = await db.query(
      'nutrition_logs',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    final restored = await service.undoDelete(
      module: DataIntegrityModule.nutrition,
      entityId: id,
      reason: AuditReason.userCorrection,
      note: 'Entry was valid.',
      localUser: 'local-user',
    );
    final afterRestore = await db.query(
      'nutrition_logs',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );

    expect(deleted.status, IntegrityStatus.deleted);
    expect(afterDelete.single['deleted_at'], isNotNull);
    expect(restored.status, IntegrityStatus.restored);
    expect(afterRestore.single['deleted_at'], isNull);
    expect((await service.loadAudit()).map((item) => item.action), [
      AuditAction.delete,
      AuditAction.undoDelete,
    ]);
  });

  test(
    'history is newest first and can filter by date, category, and keyword',
    () async {
      await _seedWater(db, idDate: '2026-07-07', amountMl: 300);
      await _seedSleep(db, idDate: '2026-07-08', minutes: 420);

      final all = await service.loadHistory();
      final filtered = await service.loadHistory(
        filter: const HistoryFilter(
          startDate: '2026-07-08',
          endDate: '2026-07-08',
          category: DataIntegrityModule.sleep,
          keyword: 'sleep',
        ),
      );

      expect(all.first.localDate, '2026-07-08');
      expect(filtered, hasLength(1));
      expect(filtered.single.module, DataIntegrityModule.sleep);
      expect(filtered.single.searchText, contains('sleep'));
    },
  );

  test(
    'detects invalid ranges, future dates, duplicates, and conflicts',
    () async {
      await db.insert('water_logs', <String, Object?>{
        'log_date': '2026-07-08',
        'amount_ml': -50,
        'logged_at': '2026-07-08T09:00:00.000Z',
        'created_at': utcNowIso(),
        'updated_at': utcNowIso(),
      });
      await _seedWater(db, idDate: '2026-07-09', amountMl: 250);
      await _seedWater(db, idDate: '2026-07-09', amountMl: 250);
      await db.insert('body_measurements', <String, Object?>{
        'measurement_date': '2026-07-08',
        'weight_kg': 80,
        'waist_in': 34,
        'chest_in': 40,
        'biceps_in': 14,
        'neck_in': 16,
        'body_fat_percent': 18,
        'notes': null,
        'created_at': utcNowIso(),
        'updated_at': utcNowIso(),
      });
      await db.insert('body_measurements', <String, Object?>{
        'measurement_date': '2026-07-08',
        'weight_kg': 95,
        'waist_in': 42,
        'chest_in': 40,
        'biceps_in': 14,
        'neck_in': 16,
        'body_fat_percent': 18,
        'notes': null,
        'created_at': utcNowIso(),
        'updated_at': utcNowIso(),
      });

      final check = await service.runIntegrityCheck(
        today: DateTime.utc(2026, 7, 8),
      );
      final issueTypes = check.issues.map((item) => item.type).toSet();

      expect(check.status, IntegrityStatus.issueFound);
      expect(issueTypes, contains(IntegrityIssueType.negativeValue));
      expect(issueTypes, contains(IntegrityIssueType.futureDate));
      expect(issueTypes, contains(IntegrityIssueType.duplicateEntry));
      expect(issueTypes, contains(IntegrityIssueType.conflictingMeasurement));
    },
  );

  test('rejects unsupported fields before writing audit records', () async {
    final id = await _seedWater(db, idDate: '2026-07-08', amountMl: 300);

    expect(
      () => service.correctEntry(
        CorrectionRequest(
          module: DataIntegrityModule.water,
          entityId: id,
          changes: const <String, Object?>{'food_name': 'Rice'},
          reason: AuditReason.userCorrection,
          localUser: 'local-user',
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect(await service.loadAudit(), isEmpty);
  });
}

Future<int> _seedWater(
  sqflite.Database db, {
  required String idDate,
  required int amountMl,
}) {
  return db.insert('water_logs', <String, Object?>{
    'log_date': idDate,
    'amount_ml': amountMl,
    'logged_at': '${idDate}T07:00:00.000Z',
    'created_at': utcNowIso(),
    'updated_at': utcNowIso(),
  });
}

Future<int> _seedSleep(
  sqflite.Database db, {
  required String idDate,
  required int minutes,
}) {
  return db.insert('sleep_logs', <String, Object?>{
    'sleep_date': idDate,
    'duration_minutes': minutes,
    'sleep_quality': 3,
    'source': 'manual',
    'created_at': utcNowIso(),
    'updated_at': utcNowIso(),
  });
}
