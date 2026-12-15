import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/bootstrap/app_bootstrap.dart';
import 'core/config/app_environment.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final bootstrap = await AppBootstrap(
    environment: AppEnvironment.production(),
  ).initialize();
  bootstrap.when(
    success: (result) {
      runApp(
        UncontrolledProviderScope(
          container: result.container,
          child: const D365OSApp(),
        ),
      );
    },
    failure: (failure) {
      runApp(BootstrapFailureApp(message: failure.message));
    },
  );
}
