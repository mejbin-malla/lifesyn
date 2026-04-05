import 'dart:async';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Background message handler is a top-level function required by FCM.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (message.notification != null) {
    final notification = message.notification!;
    await FlutterLocalNotificationsPlugin().show(
      notification.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'lifesync_channel',
          'Notifications',
          channelDescription: 'General notifications',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: message.data['route'],
    );
  }
}

/// Centralized notification manager for both local notifications and FCM.
///
/// - Local notifications use `flutter_local_notifications` and allow immediate
///   or scheduled alerts.
/// - FCM integration handles permission requests, token retrieval, and
///   forwarding incoming messages into local notifications.  When a user
///   taps a notification (local or push) the service can navigate using the
///   supplied [navigatorKey].
class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  FirebaseMessaging? _messaging;

  bool _localInitialized = false;
  GlobalKey<NavigatorState>? _navigatorKey;

  bool get _isFirebaseSupported {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Must be called once during app startup.  A navigator key is required
  /// so that tap actions can navigate to specific screens when the app is
  /// backgrounded/terminated.
  Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
    _navigatorKey = navigatorKey;

    // initialize timezone data for scheduling
    tz.initializeTimeZones();

    // initialize local plugin
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _local.initialize(initSettings,
        onDidReceiveNotificationResponse: _onSelectNotification);
    _localInitialized = true;

    if (_isFirebaseSupported) {
      _messaging = FirebaseMessaging.instance;

      // FCM permissions
      await _requestPermissions();

      // background message handler
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      // handle messages when the app is in foreground
      FirebaseMessaging.onMessage.listen(_handleFirebaseMessage);

      // when user taps a notification and opens the app
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      // handle case where app was terminated and opened via notification
      final initialMessage = await _messaging?.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpenedApp(initialMessage);
      }
    } else {
      debugPrint(
          'FCM is not supported on this platform; notifications are local only.');
    }
  }

  Future<void> _requestPermissions() async {
    if (!_isFirebaseSupported) {
      debugPrint('Skipping FCM permission call on unsupported platform.');
      return;
    }

    if (_messaging == null) {
      debugPrint(
          'No FCM instance available; skipping permission / token retrieval.');
      return;
    }

    try {
      NotificationSettings settings = await _messaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM permission status: ${settings.authorizationStatus}');
    } catch (e) {
      debugPrint('Error requesting FCM permission: $e');
    }

    try {
      final token = await _messaging!.getToken();
      debugPrint('FCM token: $token');
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }
  }

  Future<void> _handleFirebaseMessage(RemoteMessage message) async {
    // display a local notification replicating the FCM message
    final notification = message.notification;
    if (notification != null) {
      await showNotification(
        notification.hashCode,
        notification.title ?? '',
        notification.body ?? '',
        payload: message.data['route'],
      );
    }
  }

  Future<void> _handleMessageOpenedApp(RemoteMessage message) async {
    final route = message.data['route'];
    if (route != null && _navigatorKey != null) {
      _navigatorKey!.currentState?.pushNamed(route);
    }
  }

  Future<void> _onSelectNotification(NotificationResponse response) async {
    final payload = response.payload;
    if (payload != null && _navigatorKey != null) {
      _navigatorKey!.currentState?.pushNamed(payload);
    }
  }

  /// Show an immediate local notification.  An optional [id] may be used to
  /// update/replace previous notifications. [payload] can hold a named route
  /// string which will be opened if the user taps the alert.
  Future<void> showNotification(int id, String title, String body,
      {String? payload}) async {
    if (!_localInitialized) {
      debugPrint(
          'Local notifications not initialized; skipping showNotification.');
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'lifesync_channel',
      'Notifications',
      channelDescription: 'General notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();

    final details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _local.show(id, title, body, details, payload: payload);
  }

  /// Schedule a notification for a future [dateTime].
  Future<void> scheduleNotification(
      int id, String title, String body, DateTime dateTime,
      {String? payload}) async {
    if (!_localInitialized) {
      debugPrint(
          'Local notifications not initialized; skipping scheduleNotification.');
      return;
    }

    final androidDetails = AndroidNotificationDetails(
      'lifesync_channel',
      'Notifications',
      channelDescription: 'Scheduled notifications',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    final iosDetails = DarwinNotificationDetails();
    final details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _local.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(dateTime, tz.local),
      details,
      payload: payload,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
