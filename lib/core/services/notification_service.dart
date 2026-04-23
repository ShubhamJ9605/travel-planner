// ignore_for_file: avoid_print
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

import '../config/router.dart';

/// Background message handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('FCM background message: ${message.notification?.title}');
}

/// Initialises Firebase Cloud Messaging and sets up local notification display.
class NotificationService {
  NotificationService._();

  static final _messaging = FirebaseMessaging.instance;
  static final _localNotifications = FlutterLocalNotificationsPlugin();

  static const _androidChannel = AndroidNotificationChannel(
    'travel_app_high_importance',
    'Travel App Notifications',
    description: 'Booking confirmations, reminders, and deals.',
    importance: Importance.max,
  );

  /// Call once from [main] before runApp.
  static Future<void> initialize() async {
    // Register background handler.
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permissions (iOS / Android 13+).
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Android local notification channel.
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    // Initialise the plugin.
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _localNotifications.initialize(initSettings);

    // Handle foreground FCM messages.
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background application taps.
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpen);

    // Handle initial message (app killed and opened by tap).
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      // Delay slightly to ensure Router is fully initialized
      Future.delayed(const Duration(milliseconds: 500), () {
        _handleMessageOpen(initialMessage);
      });
    }

    // Get the device token (for Firestore user doc).
    final token = await _messaging.getToken();
    print('FCM Token: $token');
  }

  /// Shows a local notification when a FCM message arrives in the foreground.
  static void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  /// Extracts the 'route' payload from a tapped notification and navigates.
  static void _handleMessageOpen(RemoteMessage message) {
    print('FCM message opened: ${message.data}');
    final route = message.data['route'] as String?;
    if (route != null) {
      // Wait for currentContext to be available.
      final context = rootNavigatorKey.currentContext;
      if (context != null) {
        context.go(route);
      }
    }
  }

  /// Returns the current device FCM token.
  static Future<String?> getToken() => _messaging.getToken();
}
