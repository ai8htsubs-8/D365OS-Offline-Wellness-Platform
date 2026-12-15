import 'package:d365_ritual_os/core/notifications/notifications.dart';
import 'package:d365_ritual_os/features/dashboard/presentation/pages/notification_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('notification settings renders permission and bounded controls', (
    tester,
  ) async {
    const status = NotificationEngineStatus(
      preferences: NotificationPreferences(enabled: true),
      permissionGranted: true,
      activeReminderCount: 12,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationSettingsContent(
            status: status,
            onEnabledChanged: (_) {},
            onPrivateTextChanged: (_) {},
            onQuietHoursChanged: (_, _) {},
            onKindChanged: (_, _) {},
            onRefresh: () {},
          ),
        ),
      ),
    );

    expect(find.text('Local Notification Engine'), findsOneWidget);
    expect(find.text('Android permission granted'), findsOneWidget);
    expect(find.text('Active scheduled reminders'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Private lock-screen text'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Reminder categories'), findsOneWidget);
    expect(find.text('Morning routine'), findsOneWidget);
    expect(find.text('Missed task'), findsOneWidget);
  });
}
