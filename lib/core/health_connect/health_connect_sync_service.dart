import '../database/repositories/app_settings_repository.dart';
import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import '../profile/repositories/user_profile_repository.dart';
import '../profile/models/profile_models.dart';
import 'health_connect_client.dart';
import 'health_connect_models.dart';
import 'health_connect_repository.dart';

typedef HealthConnectClock = DateTime Function();

final class HealthConnectSyncService {
  const HealthConnectSyncService({
    required this.client,
    required this.repository,
    required this.settings,
    this.profileRepository,
    this.resolver = const HealthConnectConflictResolver(),
    this.clock = _utcNow,
  });

  static const String enabledKey = 'health_connect_enabled';
  static const Duration initialWindow = Duration(days: 30);
  static const Duration overlapWindow = Duration(hours: 24);

  final HealthConnectClient client;
  final HealthConnectRepository repository;
  final AppSettingsRepository settings;
  final UserProfileRepository? profileRepository;
  final HealthConnectConflictResolver resolver;
  final HealthConnectClock clock;

  Future<Result<HealthConnectStatus>> status() async {
    try {
      final enabled = await _enabled();
      final availability = await client.availability();
      final permissionGranted =
          availability == HealthConnectAvailability.available &&
          await client.hasPermissions();
      return Result<HealthConnectStatus>.success(
        HealthConnectStatus(
          enabled: enabled,
          availability: availability,
          permissionGranted: permissionGranted,
          lastRun: await repository.latestSyncRun(),
          sourceNames: await repository.sourceNames(),
        ),
      );
    } on Object catch (error) {
      return Result<HealthConnectStatus>.failure(
        UnknownFailure(
          message: 'Unable to load Health Connect status',
          cause: error,
        ),
      );
    }
  }

  Future<Result<HealthConnectStatus>> setEnabled(bool enabled) async {
    if (!enabled) {
      await settings.setValue(enabledKey, 'false', valueType: 'bool');
      return status();
    }
    try {
      final availability = await client.availability();
      if (availability != HealthConnectAvailability.available) {
        await _saveTerminalRun(
          state: HealthConnectSyncState.unavailable,
          message: 'Health Connect is unavailable or requires an update.',
        );
        return status();
      }
      final granted =
          await client.hasPermissions() || await client.requestPermissions();
      if (!granted) {
        await settings.setValue(enabledKey, 'false', valueType: 'bool');
        await _saveTerminalRun(
          state: HealthConnectSyncState.permissionRequired,
          message: 'Health Connect read permission was not granted.',
        );
        return status();
      }
      await settings.setValue(enabledKey, 'true', valueType: 'bool');
      final synced = await sync();
      if (synced.isFailure) {
        return Result<HealthConnectStatus>.failure(synced.failureOrNull!);
      }
      return status();
    } on Object catch (error) {
      return Result<HealthConnectStatus>.failure(
        UnknownFailure(
          message: 'Unable to update Health Connect access',
          cause: error,
        ),
      );
    }
  }

  Future<Result<HealthConnectSyncRun>> reconcile() async {
    if (!await _enabled()) {
      final now = clock().toUtc();
      return Result<HealthConnectSyncRun>.success(
        HealthConnectSyncRun(
          startedAt: now,
          completedAt: now,
          state: HealthConnectSyncState.disabled,
          fetchedCount: 0,
          insertedCount: 0,
          updatedCount: 0,
          sourceCount: 0,
          message: 'Health Connect synchronization is disabled.',
        ),
      );
    }
    return sync();
  }

  Future<Result<HealthConnectSyncRun>> sync() async {
    final startedAt = clock().toUtc();
    try {
      if (!await _enabled()) {
        return Result<HealthConnectSyncRun>.success(
          HealthConnectSyncRun(
            startedAt: startedAt,
            completedAt: startedAt,
            state: HealthConnectSyncState.disabled,
            fetchedCount: 0,
            insertedCount: 0,
            updatedCount: 0,
            sourceCount: 0,
            message: 'Health Connect synchronization is disabled.',
          ),
        );
      }
      final availability = await client.availability();
      if (availability != HealthConnectAvailability.available) {
        final run = HealthConnectSyncRun(
          startedAt: startedAt,
          completedAt: clock().toUtc(),
          state: HealthConnectSyncState.unavailable,
          fetchedCount: 0,
          insertedCount: 0,
          updatedCount: 0,
          sourceCount: 0,
          message: 'Health Connect is unavailable or requires an update.',
        );
        await repository.saveSyncRun(run);
        return Result<HealthConnectSyncRun>.success(run);
      }
      if (!await client.hasPermissions()) {
        final run = HealthConnectSyncRun(
          startedAt: startedAt,
          completedAt: clock().toUtc(),
          state: HealthConnectSyncState.permissionRequired,
          fetchedCount: 0,
          insertedCount: 0,
          updatedCount: 0,
          sourceCount: 0,
          message: 'Health Connect read permission is required.',
        );
        await repository.saveSyncRun(run);
        return Result<HealthConnectSyncRun>.success(run);
      }

      final previous = await repository.latestSyncRun();
      final lowerBound = startedAt.subtract(initialWindow);
      final overlapStart = previous?.completedAt.subtract(overlapWindow);
      final from = overlapStart != null && overlapStart.isAfter(lowerBound)
          ? overlapStart
          : lowerBound;
      final records = await client.fetch(
        from: from,
        to: startedAt,
        importedAt: startedAt,
      );
      final upsert = await repository.upsertAll(records);
      final sources = records.map((record) => record.sourceId).toSet();
      final noData = records.isEmpty;
      final run = HealthConnectSyncRun(
        startedAt: startedAt,
        completedAt: clock().toUtc(),
        state: noData
            ? HealthConnectSyncState.noData
            : HealthConnectSyncState.success,
        fetchedCount: records.length,
        insertedCount: upsert.insertedCount,
        updatedCount: upsert.updatedCount,
        sourceCount: sources.length,
        message: noData
            ? 'No Health Connect records were exposed. Check the companion app sharing settings.'
            : 'Health Connect records imported locally.',
      );
      await repository.saveSyncRun(run);
      return Result<HealthConnectSyncRun>.success(run);
    } on Object catch (error) {
      final run = HealthConnectSyncRun(
        startedAt: startedAt,
        completedAt: clock().toUtc(),
        state: HealthConnectSyncState.failed,
        fetchedCount: 0,
        insertedCount: 0,
        updatedCount: 0,
        sourceCount: 0,
        errorMessage: error.toString(),
        message: 'Health Connect sync failed; local data remains available.',
      );
      try {
        await repository.saveSyncRun(run);
      } on Object {
        // Preserve the original platform or persistence failure.
      }
      return Result<HealthConnectSyncRun>.failure(
        UnknownFailure(message: run.message!, cause: error),
      );
    }
  }

  Future<HealthConnectDailySnapshot> dailySnapshot(String localDate) async {
    return resolver.resolve(await repository.recordsByDate(localDate));
  }

  Future<List<HealthConnectRecord>> recordsInRange(DateTime from, DateTime to) {
    return repository.recordsInRange(_localDate(from), _localDate(to));
  }

  Future<Result<void>> installOrUpdate() async {
    try {
      await client.installOrUpdate();
      return const Result<void>.success(null);
    } on Object catch (error) {
      return Result<void>.failure(
        UnknownFailure(
          message: 'Unable to open Health Connect installation',
          cause: error,
        ),
      );
    }
  }

  Future<bool> _enabled() async {
    final settingEnabled =
        (await settings.getValue(enabledKey))?.toLowerCase() == 'true';
    final profile = await profileRepository?.getActive();
    final profileEnabled =
        profile == null ||
        profile.healthModules.contains(HealthModule.healthConnect);
    return settingEnabled && profileEnabled;
  }

  Future<void> _saveTerminalRun({
    required HealthConnectSyncState state,
    required String message,
  }) {
    final now = clock().toUtc();
    return repository.saveSyncRun(
      HealthConnectSyncRun(
        startedAt: now,
        completedAt: now,
        state: state,
        fetchedCount: 0,
        insertedCount: 0,
        updatedCount: 0,
        sourceCount: 0,
        message: message,
      ),
    );
  }

  String _localDate(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}

DateTime _utcNow() => DateTime.now().toUtc();
