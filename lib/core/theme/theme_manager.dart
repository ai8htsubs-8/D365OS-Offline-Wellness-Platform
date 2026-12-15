import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class ThemeManager extends StateNotifier<ThemeMode> {
  ThemeManager([super.initialMode = ThemeMode.system]);

  ThemeMode get currentMode => state;

  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}
