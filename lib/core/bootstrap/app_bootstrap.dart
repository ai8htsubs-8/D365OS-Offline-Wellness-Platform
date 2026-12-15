import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../config/app_environment.dart';
import '../config/dependency_providers.dart';
import '../database/d365_database.dart';
import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import '../logging/app_logger.dart';

final class AppBootstrapResult {
  const AppBootstrapResult({
    required this.environment,
    required this.container,
  });

  final AppEnvironment environment;
  final ProviderContainer container;
}

final class AppBootstrap {
  const AppBootstrap({required this.environment});

  final AppEnvironment environment;

  Future<Result<AppBootstrapResult>> initialize() async {
    D365Database? database;
    try {
      final supportDirectory = await getApplicationSupportDirectory();
      final logFile = File(
        path.join(supportDirectory.path, 'logs', 'd365os.log'),
      );
      database = D365Database(
        path: path.join(supportDirectory.path, 'd365os.sqlite'),
      );
      await database.open();

      final container = ProviderContainer(
        overrides: <Override>[
          appEnvironmentProvider.overrideWithValue(environment),
          logStoreProvider.overrideWithValue(FileLogStore(logFile)),
          d365DatabaseProvider.overrideWithValue(database),
        ],
      );
      await container.read(profileMigrationServiceProvider).ensureProfile();
      await container
          .read(appLoggerProvider)
          .info(
            'Application bootstrap completed',
            metadata: <String, Object?>{'environment': environment.name},
          );
      final notificationSync = await container
          .read(notificationEngineProvider)
          .reconcile();
      if (notificationSync.isFailure) {
        await container
            .read(appLoggerProvider)
            .warning(
              'Local notification reconciliation deferred',
              metadata: <String, Object?>{
                'reason': notificationSync.failureOrNull!.message,
              },
            );
      }
      final healthSync = await container
          .read(healthConnectSyncServiceProvider)
          .reconcile();
      if (healthSync.isFailure) {
        await container
            .read(appLoggerProvider)
            .warning(
              'Health Connect reconciliation deferred',
              metadata: <String, Object?>{
                'reason': healthSync.failureOrNull!.message,
              },
            );
      }
      return Result<AppBootstrapResult>.success(
        AppBootstrapResult(environment: environment, container: container),
      );
    } on Object catch (error) {
      await database?.close();
      return Result<AppBootstrapResult>.failure(
        UnknownFailure(message: 'Application bootstrap failed', cause: error),
      );
    }
  }
}
