import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'api_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class PushService {
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  bool firebaseReady = false;
  String? currentToken;
  String statusMessage = 'Not initialized';

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'queue_alerts',
    'Queue Alerts',
    description: 'Notifications when your queue ticket is called or updated.',
    importance: Importance.max,
  );

  Future<void> initialize() async {
    if (kIsWeb) {
      statusMessage = 'Web platform';
      return;
    }

    try {
      await Firebase.initializeApp();
      firebaseReady = true;
    } catch (e) {
      // Allows flutter run to work cleanly even before google-services.json / GoogleService-Info.plist are added
      firebaseReady = false;
      statusMessage = 'Firebase config missing (google-services.json / GoogleService-Info.plist)';
      return;
    }

    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      await _localNotifications.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
      );

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(_channel);

      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        statusMessage = 'Permission denied';
        return;
      }

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      currentToken = await messaging.getToken();
      statusMessage = currentToken != null ? 'Active (FCM ready)' : 'Waiting for token';

      FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
        final notif = msg.notification;
        if (notif == null) return;
        _localNotifications.show(
          notif.hashCode,
          notif.title ?? 'Queue Manager',
          notif.body ?? '',
          NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              channelDescription: _channel.description,
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
          ),
        );
      });
    } catch (e) {
      statusMessage = 'FCM init error: $e';
    }
  }

  Future<void> syncTokenWithBackend(ApiService api) async {
    if (!firebaseReady || api.token == null) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final token = currentToken ?? await messaging.getToken();
      if (token == null || token.isEmpty) return;
      currentToken = token;
      final platform = Platform.isIOS ? 'ios' : 'android';
      await api.registerDeviceToken(
        token: token,
        platform: platform,
        deviceName: Platform.isIOS ? 'iOS Device' : 'Android Device',
      );
      statusMessage = 'Active ($platform)';

      messaging.onTokenRefresh.listen((newToken) async {
        currentToken = newToken;
        if (api.token != null) {
          try {
            await api.registerDeviceToken(
              token: newToken,
              platform: platform,
              deviceName: Platform.isIOS ? 'iOS Device' : 'Android Device',
            );
          } catch (_) {}
        }
      });
    } catch (_) {}
  }

  Future<void> unregisterFromBackend(ApiService api) async {
    if (currentToken == null || api.token == null) return;
    try {
      await api.unregisterDeviceToken(currentToken!);
    } catch (_) {}
  }
}
