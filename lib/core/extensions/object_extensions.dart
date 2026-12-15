import 'package:flutter/foundation.dart';

extension ObjectLogExtension on Object? {
  String get runtimeLabel => kDebugMode ? toString() : runtimeType.toString();
}
