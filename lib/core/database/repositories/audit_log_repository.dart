import '../models/audit_log_model.dart';
import 'sqlite_repository_base.dart';

abstract interface class AuditLogRepositoryContract {
  Future<AuditLogModel> create(AuditLogModel model);
  Future<List<AuditLogModel>> list();
}

final class AuditLogRepository extends SqliteRepositoryBase<AuditLogModel>
    implements AuditLogRepositoryContract {
  AuditLogRepository(super.db)
    : super(tableName: 'audit_logs', fromMap: AuditLogModel.fromMap);

  @override
  Future<AuditLogModel> create(AuditLogModel model) => insert(model.toMap());

  @override
  Future<List<AuditLogModel>> list() =>
      queryAll(orderBy: 'created_at ASC, id ASC');
}
