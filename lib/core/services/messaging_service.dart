import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Background message handler — must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message received: ${message.messageId}');
}

/// Notification settings state
class NotificationSettings {
  final bool permissionGranted;
  final String? fcmToken;

  const NotificationSettings({
    this.permissionGranted = false,
    this.fcmToken,
  });

  NotificationSettings copyWith({
    bool? permissionGranted,
    String? fcmToken,
  }) {
    return NotificationSettings(
      permissionGranted: permissionGranted ?? this.permissionGranted,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}

/// Messaging service — manages FCM token, permissions, and incoming messages
class MessagingService extends StateNotifier<NotificationSettings> {
  MessagingService() : super(const NotificationSettings());

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  /// Call once at app start (after Firebase.initializeApp)
  Future<void> initialize() async {
    // Web does not support background handlers, only register on non-web
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);
    }

    // Request permission (required on iOS and web)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    final granted =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;

    debugPrint('Notification permission: ${settings.authorizationStatus}');

    // Get FCM token (web uses VAPID key — set in Firebase Console)
    String? token;
    try {
      token = await _messaging.getToken();
      debugPrint('FCM Token: $token');
    } catch (e) {
      debugPrint('Failed to get FCM token: $e');
    }

    state = state.copyWith(permissionGranted: granted, fcmToken: token);

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM token refreshed: $newToken');
      state = state.copyWith(fcmToken: newToken);
      // TODO: Sync new token to user's Firestore document
    });

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
          'Foreground message: ${message.notification?.title} — ${message.notification?.body}');
      // TODO: Show in-app notification banner via overlay or snackbar
    });

    // Tapped notification (app in background, notification opened)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Notification tapped: ${message.data}');
      // TODO: Navigate to relevant screen based on message.data['route']
    });

    // Check if app was launched from a notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App launched from notification: ${initialMessage.data}');
      // TODO: Handle cold-start deep link from notification
    }
  }
}

/// Provider for the messaging service
final messagingServiceProvider =
    StateNotifierProvider<MessagingService, NotificationSettings>((ref) {
  return MessagingService();
});

/// Convenience provider to check if notifications are enabled
final notificationsEnabledProvider = Provider<bool>((ref) {
  return ref.watch(messagingServiceProvider).permissionGranted;
});

/// Convenience provider to get the current FCM token
final fcmTokenProvider = Provider<String?>((ref) {
  return ref.watch(messagingServiceProvider).fcmToken;
});
