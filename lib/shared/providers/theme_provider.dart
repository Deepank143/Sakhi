import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';

/// Theme mode notifier for persisting theme preference
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final Box _box;

  ThemeModeNotifier(this._box) : super(_loadTheme(_box));

  static ThemeMode _loadTheme(Box box) {
    // BUG FIX: Default to 'light' instead of 'system' per user request
    final themeString = box.get(AppConstants.themeKey, defaultValue: 'light');
    switch (themeString) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.light;
    }
  }

  void setTheme(ThemeMode mode) {
    state = mode;
    String themeString;
    switch (mode) {
      case ThemeMode.light:
        themeString = 'light';
        break;
      case ThemeMode.dark:
        themeString = 'dark';
        break;
      default:
        themeString = 'light';
    }
    _box.put(AppConstants.themeKey, themeString);
  }

  void toggleTheme() {
    if (state == ThemeMode.light) {
      setTheme(ThemeMode.dark);
    } else {
      setTheme(ThemeMode.light);
    }
  }
}

/// Theme mode provider - requires hiveBoxProvider to be overridden
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  throw UnimplementedError('Must be overridden after Hive init');
});
