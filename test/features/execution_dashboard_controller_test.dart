import 'package:d365_ritual_os/core/config/dependency_providers.dart';
import 'package:d365_ritual_os/core/database/d365_database.dart';
import 'package:d365_ritual_os/core/database/enums/database_enums.dart';
import 'package:d365_ritual_os/core/database/repositories/app_settings_repository.dart';
import 'package:d365_ritual_os/core/database/repositories/ritual_task_repository.dart';
import 'package:d365_ritual_os/core/security/app_setup_repository.dart';
import 'package:d365_ritual_os/features/dashboard/application/execution_dashboard_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late D365Database database;
  late AppSetupRepository setupRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = D365Database.inMemory(factory: databaseFactoryFfi);
    await database.open();
    setupRepository = AppSetupRepository(
      settingsRepository: AppSettingsRepository(database.requireOpenDatabase()),
    );
    await setupRepository.completeInitialSetup(
      startDate: DateTime.utc(2026, 7, 1),
    );
    await setupRepository.markSessionAuthenticated();
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'execution dashboard provider loads a real planning engine state',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          d365DatabaseProvider.overrideWithValue(database),
          appSetupRepositoryProvider.overrideWithValue(setupRepository),
          executionDashboardClockProvider.overrideWithValue(
            () => DateTime.utc(2026, 7, 6, 9, 30),
          ),
        ],
      );
      addTearDown(container.dispose);

      final state = await container
          .read(executionDashboardProvider.future)
          .timeout(const Duration(seconds: 10));

      expect(state.plan.journeyState.currentDayNumber, 6);
      expect(state.plan.mission.title, 'Consistency Day');
      expect(state.tasks.map((task) => task.title), contains('Morning Water'));
      expect(state.progress.disciplineScore, isNotNull);
      expect(state.progress.disciplineScore!, inInclusiveRange(0, 100));
      expect(state.progress.transformationSnapshot, isNotNull);
      expect(
        state.progress.transformationSnapshot!.overallTransformationScore,
        inInclusiveRange(0, 100),
      );
      expect(
        state.progress.transformationSnapshot!.nextBestAction.title,
        isNotEmpty,
      );
      expect(state.progress.currentPriority, isNotEmpty);
      expect(state.progress.warnings, isNotEmpty);
      expect(state.progress.recommendations, isNotEmpty);
    },
  );
  test(
    'task status updates persist through the dashboard controller',
    () async {
      final container = ProviderContainer(
        overrides: <Override>[
          d365DatabaseProvider.overrideWithValue(database),
          appSetupRepositoryProvider.overrideWithValue(setupRepository),
          executionDashboardClockProvider.overrideWithValue(
            () => DateTime.utc(2026, 7, 6, 9, 30),
          ),
        ],
      );
      addTearDown(container.dispose);

      final state = await container.read(executionDashboardProvider.future);
      final controller = container.read(executionDashboardControllerProvider);
      final repository = RitualTaskRepository(database.requireOpenDatabase());
      final morningWater = state.tasks.firstWhere(
        (task) => task.title == 'Morning Water',
      );

      await controller.updateTaskStatus(
        task: morningWater,
        status: TaskStatus.completed,
        now: DateTime.utc(2026, 7, 6, 9, 45),
      );
      final completed = (await repository.getByDate(
        '2026-07-06',
      )).firstWhere((task) => task.id == morningWater.id);
      expect(completed.status, TaskStatus.completed);
      expect(completed.completedAt, isNotNull);

      await controller.updateTaskStatus(
        task: completed,
        status: TaskStatus.skipped,
        now: DateTime.utc(2026, 7, 6, 10),
      );
      final skipped = (await repository.getByDate(
        '2026-07-06',
      )).firstWhere((task) => task.id == morningWater.id);
      expect(skipped.status, TaskStatus.skipped);
      expect(skipped.completedAt, isNull);
    },
  );
}
