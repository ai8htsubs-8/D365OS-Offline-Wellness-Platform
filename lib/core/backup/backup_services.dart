import '../exceptions/result.dart';
import 'backup_metadata.dart';

abstract interface class BackupRepository {
  Future<Result<void>> saveMetadata(BackupMetadata metadata);
  Future<Result<List<BackupMetadata>>> listBackups();
}

abstract interface class BackupService {
  Future<Result<BackupMetadata>> createBackup();
}

abstract interface class RestoreService {
  Future<Result<void>> restore(BackupMetadata metadata);
}

abstract interface class ExportService {
  Future<Result<Uri>> exportBackup(BackupMetadata metadata);
}

abstract interface class ImportService {
  Future<Result<BackupMetadata>> importBackup(Uri source);
}
