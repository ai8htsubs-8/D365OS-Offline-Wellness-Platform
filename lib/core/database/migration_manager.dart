import '../exceptions/failure.dart';
import '../exceptions/result.dart';

final class MigrationStep {
  const MigrationStep({
    required this.fromVersion,
    required this.toVersion,
    required this.description,
  });

  final int fromVersion;
  final int toVersion;
  final String description;
}

final class MigrationManager {
  const MigrationManager({required List<MigrationStep> migrations})
    : _migrations = migrations;

  factory MigrationManager.empty() =>
      const MigrationManager(migrations: <MigrationStep>[]);

  final List<MigrationStep> _migrations;

  Future<Result<List<MigrationStep>>> plan({
    required int currentVersion,
    required int targetVersion,
  }) async {
    if (currentVersion > targetVersion) {
      return const Result<List<MigrationStep>>.failure(
        DatabaseFailure(message: 'Database downgrade is not supported'),
      );
    }
    if (currentVersion == targetVersion) {
      return const Result<List<MigrationStep>>.success(<MigrationStep>[]);
    }

    final steps = <MigrationStep>[];
    var cursor = currentVersion;
    while (cursor < targetVersion) {
      final step = _migrations
          .where((migration) => migration.fromVersion == cursor)
          .firstOrNull;
      if (step == null) {
        return Result<List<MigrationStep>>.failure(
          DatabaseFailure(message: 'Missing migration from version $cursor'),
        );
      }
      steps.add(step);
      cursor = step.toVersion;
    }
    return Result<List<MigrationStep>>.success(
      List<MigrationStep>.unmodifiable(steps),
    );
  }
}
