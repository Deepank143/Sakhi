import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';

/// User profile model
class UserProfile {
  final String? id;
  final String name;
  final String email;
  final String mobile;
  final int age;
  final double height;
  final double weight;
  final DateTime? lastPeriodDate;
  final int cycleLength;
  final int periodLength;
  final bool hasIrregularCycle;
  final List<String> selectedGoals;
  final String locale;
  final bool onboardingComplete;
  final bool isDemoMode;

  UserProfile({
    this.id,
    this.name = '',
    this.email = '',
    this.mobile = '',
    this.age = 0,
    this.height = 0,
    this.weight = 0,
    this.lastPeriodDate,
    this.cycleLength = AppConstants.defaultCycleLength,
    this.periodLength = AppConstants.defaultPeriodLength,
    this.hasIrregularCycle = false,
    this.selectedGoals = const [],
    this.locale = 'en',
    this.onboardingComplete = false,
    this.isDemoMode = true,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    int? age,
    double? height,
    double? weight,
    DateTime? lastPeriodDate,
    int? cycleLength,
    int? periodLength,
    bool? hasIrregularCycle,
    List<String>? selectedGoals,
    String? locale,
    bool? onboardingComplete,
    bool? isDemoMode,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      lastPeriodDate: lastPeriodDate ?? this.lastPeriodDate,
      cycleLength: cycleLength ?? this.cycleLength,
      periodLength: periodLength ?? this.periodLength,
      hasIrregularCycle: hasIrregularCycle ?? this.hasIrregularCycle,
      selectedGoals: selectedGoals ?? this.selectedGoals,
      locale: locale ?? this.locale,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      isDemoMode: isDemoMode ?? this.isDemoMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mobile': mobile,
      'age': age,
      'height': height,
      'weight': weight,
      'lastPeriodDate': lastPeriodDate?.toIso8601String(),
      'cycleLength': cycleLength,
      'periodLength': periodLength,
      'hasIrregularCycle': hasIrregularCycle,
      'selectedGoals': selectedGoals,
      'locale': locale,
      'onboardingComplete': onboardingComplete,
      'isDemoMode': isDemoMode,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      height: (json['height'] as num?)?.toDouble() ?? 0,
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      lastPeriodDate: json['lastPeriodDate'] != null
          ? DateTime.parse(json['lastPeriodDate'] as String)
          : null,
      cycleLength:
          json['cycleLength'] as int? ?? AppConstants.defaultCycleLength,
      periodLength:
          json['periodLength'] as int? ?? AppConstants.defaultPeriodLength,
      hasIrregularCycle: json['hasIrregularCycle'] as bool? ?? false,
      selectedGoals: (json['selectedGoals'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      locale: json['locale'] as String? ?? 'en',
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      isDemoMode: json['isDemoMode'] as bool? ?? true,
    );
  }
}

/// User profile state notifier
class UserProfileNotifier extends StateNotifier<UserProfile> {
  final Box _box;

  UserProfileNotifier(this._box) : super(_loadFromStorage(_box));

  static UserProfile _loadFromStorage(Box box) {
    final data = box.get(AppConstants.userProfileKey);
    if (data != null && data is Map) {
      return UserProfile.fromJson(Map<String, dynamic>.from(data));
    }
    return UserProfile();
  }

  Future<void> _saveToStorage() async {
    // Ensure the profile ID matches the Firebase UID if available
    // This links the "Guest" profile to the Secure Cloud ID
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && state.id != user.uid) {
      state = state.copyWith(id: user.uid);
    }
    try {
      await _box.put(AppConstants.userProfileKey, state.toJson());
    } catch (e) {
      debugPrint('Hive write failed: $e');
    }
    _syncToCloud();
  }

  void updateProfile(UserProfile profile) {
    state = profile;
    unawaited(_saveToStorage());
  }

  void updateLocale(String locale) {
    state = state.copyWith(locale: locale);
    unawaited(_saveToStorage());
  }

  void updatePersonalInfo({
    String? name,
    String? email,
    String? mobile,
    int? age,
    double? height,
    double? weight,
  }) {
    state = state.copyWith(
      name: name,
      email: email,
      mobile: mobile,
      age: age,
      height: height,
      weight: weight,
    );
    unawaited(_saveToStorage());
  }

  void updateCycleInfo({
    DateTime? lastPeriodDate,
    int? cycleLength,
    int? periodLength,
    bool? hasIrregularCycle,
  }) {
    state = state.copyWith(
      lastPeriodDate: lastPeriodDate,
      cycleLength: cycleLength,
      periodLength: periodLength,
      hasIrregularCycle: hasIrregularCycle,
    );
    unawaited(_saveToStorage());
  }

  void setSelectedGoals(List<String> goals) {
    state = state.copyWith(selectedGoals: goals);
    unawaited(_saveToStorage());
  }

  void completeOnboarding() {
    state = state.copyWith(onboardingComplete: true);
    unawaited(_saveToStorage());
  }

  void setDemoMode(bool enabled) {
    state = state.copyWith(isDemoMode: enabled);
    unawaited(_saveToStorage());
  }

  void logout() {
    state = UserProfile();
    unawaited(_saveToStorage());
  }

  // Cloud Sync Logic
  Future<void> _syncToCloud() async {
    // Only sync if user has an ID (authenticated)
    if (state.id != null && state.id!.isNotEmpty) {
      try {
        final firestore = FirebaseFirestore.instance;
        await firestore.collection('users').doc(state.id).set(
              state.toJson(),
              SetOptions(merge: true),
            );
      } catch (e) {
        debugPrint('Cloud sync failed: $e');
      }
    }
  }
}

/// Hive box provider
final hiveBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

/// User profile provider
final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  final box = ref.watch(hiveBoxProvider);
  return UserProfileNotifier(box);
});

/// Is onboarded provider
final isOnboardedProvider = Provider<bool>((ref) {
  return ref.watch(userProfileProvider).onboardingComplete;
});

/// Current locale provider
final localeProvider = Provider<String>((ref) {
  return ref.watch(userProfileProvider).locale;
});
