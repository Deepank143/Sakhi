import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider for accessibility state
final accessibilityServiceProvider =
    StateNotifierProvider<AccessibilityNotifier, AccessibilityState>((ref) {
  return AccessibilityNotifier();
});

/// State class for accessibility settings
class AccessibilityState {
  final bool highContrast;
  final double fontScaleFactor;
  final bool reduceMotion;

  const AccessibilityState({
    this.highContrast = false,
    this.fontScaleFactor = 1.0,
    this.reduceMotion = false,
  });

  AccessibilityState copyWith({
    bool? highContrast,
    double? fontScaleFactor,
    bool? reduceMotion,
  }) {
    return AccessibilityState(
      highContrast: highContrast ?? this.highContrast,
      fontScaleFactor: fontScaleFactor ?? this.fontScaleFactor,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }
}

/// Notifier to manage accessibility state
class AccessibilityNotifier extends StateNotifier<AccessibilityState> {
  AccessibilityNotifier() : super(const AccessibilityState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    state = AccessibilityState(
      highContrast: prefs.getBool('a11y_high_contrast') ?? false,
      fontScaleFactor: prefs.getDouble('a11y_font_scale') ?? 1.0,
      reduceMotion: prefs.getBool('a11y_reduce_motion') ?? false,
    );
  }

  Future<void> toggleHighContrast(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('a11y_high_contrast', value);
    state = state.copyWith(highContrast: value);
  }

  Future<void> setFontScale(double scale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('a11y_font_scale', scale);
    state = state.copyWith(fontScaleFactor: scale);
  }

  Future<void> toggleReduceMotion(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('a11y_reduce_motion', value);
    state = state.copyWith(reduceMotion: value);
  }
}
