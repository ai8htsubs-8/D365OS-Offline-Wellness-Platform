import 'package:flutter/widgets.dart';

import '../security/session_manager.dart';

final class AppLifecycleObserver extends WidgetsBindingObserver {
  AppLifecycleObserver({required this.sessionManager, required this.clock});

  final SessionManager sessionManager;
  final DateTime Function() clock;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      sessionManager.markActivity(clock());
    }
  }
}
