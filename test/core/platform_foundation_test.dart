import 'package:d365_ritual_os/core/backup/backup_metadata.dart';
import 'package:d365_ritual_os/core/database/migration_manager.dart';
import 'package:d365_ritual_os/core/exceptions/failure.dart';
import 'package:d365_ritual_os/core/exceptions/result.dart';
import 'package:d365_ritual_os/core/health/health_metric.dart';
import 'package:d365_ritual_os/core/health/health_provider.dart';
import 'package:d365_ritual_os/core/health/health_reading.dart';
import 'package:d365_ritual_os/core/logging/app_logger.dart';
import 'package:d365_ritual_os/core/logging/log_level.dart';
import 'package:d365_ritual_os/core/notifications/notification_service.dart';
import 'package:d365_ritual_os/core/notifications/reminder.dart';
import 'package:d365_ritual_os/core/notifications/reminder_repository.dart';
import 'package:d365_ritual_os/core/notifications/reminder_scheduler.dart';
import 'package:d365_ritual_os/core/router/app_route.dart';
import 'package:d365_ritual_os/core/router/app_router.dart';
import 'package:d365_ritual_os/core/rules/daily_plan_generator.dart';
import 'package:d365_ritual_os/core/rules/recommendation.dart';
import 'package:d365_ritual_os/core/rules/rule.dart';
import 'package:d365_ritual_os/core/rules/rule_engine.dart';
import 'package:d365_ritual_os/core/security/pin_hasher.dart';
import 'package:d365_ritual_os/core/settings/app_settings.dart';
import 'package:d365_ritual_os/core/theme/app_theme.dart';
import 'package:d365_ritual_os/core/theme/theme_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('success exposes a typed value and maps through when', () {
      final result = Result<int>.success(7);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 7);
      expect(result.failureOrNull, isNull);
      expect(result.when(success: (value) => value * 2, failure: (_) => 0), 14);
    });

    test('failure exposes typed failure details', () {
      final failure = ValidationFailure(message: 'PIN is required');
      final result = Result<int>.failure(failure);

      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, same(failure));
      expect(
        result.when(success: (_) => 'ok', failure: (value) => value.message),
        'PIN is required',
      );
    });
  });

  group('Theme system', () {
    test('defines light and dark Material themes plus core tokens', () {
      expect(AppTheme.light.colorScheme.brightness, Brightness.light);
      expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
      expect(AppSpacing.md, 16);
      expect(AppRadius.md, 16);
      expect(IvoryColors.canvas, const Color(0xFFF2EEE6));
      expect(IvoryColors.deepForest, const Color(0xFF102E29));
      expect(AppTypography.displayFamily, 'Sora');
      expect(AppTypography.bodyFamily, 'Inter');
      expect(AppIconSizes.md, 24);
      expect(AppDurations.normal, const Duration(milliseconds: 250));
    });

    test('theme manager updates theme mode without global mutable state', () {
      final manager = ThemeManager();

      expect(manager.currentMode, ThemeMode.system);
      manager.setThemeMode(ThemeMode.dark);

      expect(manager.currentMode, ThemeMode.dark);
    });
  });

  group('Routing', () {
    test('declares every platform route required by the milestone', () {
      final paths = AppRoute.values.map((route) => route.path).toSet();

      expect(
        paths,
        containsAll(<String>{
          '/',
          '/auth',
          '/dashboard',
          '/tasks',
          '/workout',
          '/nutrition',
          '/water',
          '/sleep',
          '/measurements',
          '/progress',
          '/grooming',
          '/scalp',
          '/smoking',
          '/reports',
          '/settings',
          '/backup',
          '/watch',
          '/unknown',
        }),
      );
    });

    test('creates a GoRouter with splash as the initial route', () {
      final router = createAppRouter();

      expect(router.routeInformationProvider.value.uri.path, '/');
    });
  });

  group('Security', () {
    test('pin hasher creates salted hashes and verifies candidate pins', () {
      final hasher = PinHasher();
      final salt = hasher.generateSalt();
      final hash = hasher.hashPin(pin: '123456', salt: salt);

      expect(salt, isNotEmpty);
      expect(hash, isNot('123456'));
      expect(hasher.verifyPin(pin: '123456', salt: salt, hash: hash), isTrue);
      expect(hasher.verifyPin(pin: '654321', salt: salt, hash: hash), isFalse);
    });
  });

  group('Database foundation', () {
    test(
      'empty migration manager accepts an unchanged schema version',
      () async {
        final manager = MigrationManager.empty();
        final result = await manager.plan(currentVersion: 0, targetVersion: 0);

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull, isEmpty);
      },
    );
  });

  group('Rule engine', () {
    test(
      'evaluates reusable rules by priority and generates recommendations',
      () async {
        final engine = RuleEngine(
          rules: <Rule>[
            _TestRule(
              id: 'low',
              priority: RulePriority.low,
              recommendationTitle: 'Low priority recommendation',
            ),
            _TestRule(
              id: 'critical',
              priority: RulePriority.critical,
              recommendationTitle: 'Critical recommendation',
            ),
          ],
        );
        final context = RuleContext(
          now: DateTime.utc(2026, 7, 5),
          facts: const <String, Object?>{},
        );

        final results = await engine.evaluate(context);
        final plan = await DailyPlanGenerator(
          ruleEngine: engine,
        ).generate(context);

        expect(results.map((result) => result.ruleId), <String>[
          'critical',
          'low',
        ]);
        expect(
          plan.valueOrNull?.recommendations.map((item) => item.title),
          <String>['Critical recommendation', 'Low priority recommendation'],
        );
      },
    );
  });

  group('Notification engine', () {
    test(
      'scheduler sends only due active reminders through injectable services',
      () async {
        final now = DateTime.utc(2026, 7, 5, 8);
        final repository = InMemoryReminderRepository(<Reminder>[
          Reminder(
            id: 'due',
            category: ReminderCategory.ritual,
            priority: ReminderPriority.high,
            scheduledAt: now.subtract(const Duration(minutes: 1)),
            policy: ReminderPolicy.active(),
          ),
          Reminder(
            id: 'future',
            category: ReminderCategory.task,
            priority: ReminderPriority.low,
            scheduledAt: now.add(const Duration(minutes: 5)),
            policy: ReminderPolicy.active(),
          ),
        ]);
        final service = RecordingNotificationService();
        final scheduler = ReminderScheduler(
          repository: repository,
          notificationService: service,
        );

        final result = await scheduler.scheduleDueReminders(now: now);

        expect(result.valueOrNull, 1);
        expect(service.scheduledReminderIds, <String>['due']);
      },
    );
  });

  group('Health abstraction', () {
    test(
      'manual provider returns readings without vendor integration',
      () async {
        final reading = HealthReading(
          id: 'reading-1',
          metric: HealthMetric.steps,
          value: 1200,
          unit: 'count',
          recordedAt: DateTime.utc(2026, 7, 5, 7),
          source: 'manual',
        );
        final provider = ManualHealthProvider(
          readings: <HealthReading>[reading],
        );

        final result = await provider.fetchReadings(
          metric: HealthMetric.steps,
          from: DateTime.utc(2026, 7, 5),
          to: DateTime.utc(2026, 7, 6),
        );

        expect(result.valueOrNull, <HealthReading>[reading]);
      },
    );
  });

  group('Backup foundation', () {
    test('backup metadata round trips through JSON', () {
      final metadata = BackupMetadata(
        id: 'backup-1',
        schemaVersion: 1,
        createdAt: DateTime.utc(2026, 7, 5),
        appVersion: '1.0.0+1',
        checksum: 'abc123',
      );

      expect(BackupMetadata.fromJson(metadata.toJson()), metadata);
    });
  });

  group('Logging', () {
    test('app logger stores sanitized local log entries', () async {
      final store = MemoryLogStore();
      final logger = AppLogger(store: store);

      await logger.info(
        'Platform initialized',
        metadata: const <String, Object?>{'module': 'bootstrap'},
      );

      expect(store.entries, hasLength(1));
      expect(store.entries.single.level, LogLevel.info);
      expect(store.entries.single.message, 'Platform initialized');
    });
  });

  group('Settings', () {
    test('app settings are strongly typed and serializable', () {
      final settings = AppSettings.defaults().copyWith(
        appearance: const AppearanceSettings(themeMode: ThemeMode.dark),
      );

      final restored = AppSettings.fromJson(settings.toJson());

      expect(restored.appearance.themeMode, ThemeMode.dark);
      expect(restored.security.autoLockEnabled, isTrue);
      expect(restored.notifications.enabled, isFalse);
      expect(restored.notifications.quietStartHour, 22);
      expect(restored.notifications.quietEndHour, 6);
    });
  });
}

final class _TestRule extends Rule {
  _TestRule({
    required super.id,
    required super.priority,
    required this.recommendationTitle,
  }) : super(category: RuleCategory.system);

  final String recommendationTitle;

  @override
  Future<RuleResult> evaluate(RuleContext context) async {
    return RuleResult.matched(
      ruleId: id,
      recommendations: <Recommendation>[
        Recommendation(
          id: '$id-recommendation',
          title: recommendationTitle,
          type: RecommendationType.action,
          priority: RecommendationPriority.medium,
          createdAt: context.now,
        ),
      ],
    );
  }
}
