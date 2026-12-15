import '../exceptions/result.dart';
import 'database_manager.dart';
import 'migration_manager.dart';

final class DatabaseInitializer {
  const DatabaseInitializer({
    required this.databaseManager,
    required this.migrationManager,
  });

  final DatabaseManager databaseManager;
  final MigrationManager migrationManager;

  Future<Result<void>> initialize({
    required String path,
    required int currentVersion,
    required int targetVersion,
  }) async {
    final plan = await migrationManager.plan(
      currentVersion: currentVersion,
      targetVersion: targetVersion,
    );
    if (plan.isFailure) {
      return Result<void>.failure(plan.failureOrNull!);
    }
    return databaseManager.open(
      path: path,
      version: targetVersion == 0 ? 1 : targetVersion,
    );
  }
}
