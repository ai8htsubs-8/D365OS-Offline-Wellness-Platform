import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/visualization_engine_service.dart';

final visualizationEngineServiceProvider = Provider<VisualizationEngineService>(
  (ref) => const VisualizationEngineService(),
);
