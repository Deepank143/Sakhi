import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Auth upgrade state
class AuthUpgradeState {
  final bool isAnonymous;
  final bool isUpgrading;
  final String? email;
  final String? errorMessage;

  const AuthUpgradeState({
    this.isAnonymous = true,
    this.isUpgrading = false,
    this.email,
    this.errorMessage,
  });

  AuthUpgradeState copyWith({
    bool? isAnonymous,
    bool? isUpgrading,
    String? email,
    String? errorMessage,
  }) {
    return AuthUpgradeState(
      isAnonymous: isAnonymous ?? this.isAnonymous,
      isUpgrading: isUpgrading ?? this.isUpgrading,
      email: email ?? this.email,
      errorMessage: errorMessage,
    );
  }
}

/// Service to upgrade anonymous Firebase users to a named account.
///
/// Anonymous UIDs are not persistent — clearing browser storage creates a
/// new UID and orphans all cloud data. Linking the anonymous account to a
/// real credential (email/password) makes the UID permanent and prevents
/// data loss.
class AuthUpgradeService extends StateNotifier<AuthUpgradeState> {
  AuthUpgradeService() : super(const AuthUpgradeState()) {
    _refresh();
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;

  void _refresh() {
    final user = _auth.currentUser;
    state = state.copyWith(
      isAnonymous: user?.isAnonymous ?? true,
      email: user?.email,
    );
  }

  /// Upgrade anonymous account by linking an email + password credential.
  /// The anonymous UID is preserved — all existing data stays intact.
  Future<void> linkWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) return;

    state = state.copyWith(isUpgrading: true, errorMessage: null);

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      await user.linkWithCredential(credential);
      // Send verification email
      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }
      _refresh();
      state = state.copyWith(isUpgrading: false);
      debugPrint('Auth upgrade successful: ${user.email}');
    } on FirebaseAuthException catch (e) {
      debugPrint('Auth upgrade failed: ${e.code} — ${e.message}');
      state = state.copyWith(
        isUpgrading: false,
        errorMessage: _friendlyError(e.code),
      );
    } catch (e) {
      state = state.copyWith(
        isUpgrading: false,
        errorMessage: 'Something went wrong. Please try again.',
      );
    }
  }

  /// Re-send verification email
  Future<void> resendVerificationEmail() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      debugPrint('Failed to resend verification: $e');
    }
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered. Try signing in instead.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'credential-already-in-use':
        return 'This account already exists. Your data has been preserved.';
      default:
        return 'Account creation failed. Please try again.';
    }
  }
}

/// Provider for the auth upgrade service
final authUpgradeServiceProvider =
    StateNotifierProvider<AuthUpgradeService, AuthUpgradeState>((ref) {
  return AuthUpgradeService();
});

/// True if the current user is still anonymous
final isAnonymousUserProvider = Provider<bool>((ref) {
  return ref.watch(authUpgradeServiceProvider).isAnonymous;
});
