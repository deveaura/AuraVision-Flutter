import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../firebase_options.dart';
import '../constants/app_preferences.dart';

// Create a top-level variable for local notifications plugin
final _localNotifications = FlutterLocalNotificationsPlugin();
bool _isFlutterLocalNotificationsInitialized = false;

// Setup channel for Android
const _channel = AndroidNotificationChannel(
  'high_importance_channel', // id
  'High Importance Notifications', // title
  description: 'This channel is used for important notifications.',
  importance: Importance.high,
);

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Setup local notifications if not already initialized
  if (!_isFlutterLocalNotificationsInitialized) {
    await _setupLocalNotifications();
  }

  await _showNotification(message);
}

// Extracted as a separate function so it can be used in both foreground and background
Future<void> _setupLocalNotifications() async {
  if (_isFlutterLocalNotificationsInitialized) {
    return;
  }

  // android initialization
  await _localNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();

  await _localNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(_channel);

  const initializationSettingsAndroid = AndroidInitializationSettings(
    '@drawable/ic_stat_aura_vision',
  );

  const initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await _localNotifications.initialize(initializationSettings);
  _isFlutterLocalNotificationsInitialized = true;
}

Future<void> _showNotification(RemoteMessage message) async {
  try {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        await _getNotificationDetails(),
        payload: message.data.toString(),
      );
    }
  } catch (e) {
    debugPrint('Error showing notification: $e');
  }
}

Future<NotificationDetails> _getNotificationDetails() async {
  final pref = await SharedPreferencesWithCache.create(
    cacheOptions: SharedPreferencesWithCacheOptions(
      allowList: AppPreferences.allowedList.toSet(),
    ),
  );
  final selectedSound =
      pref.getString(AppPreferences.notificationSound) ?? 'default';

  final androidDetails = AndroidNotificationDetails(
    'high_importance_channel',
    'High Importance Notifications',
    channelDescription: 'This channel is used for important notifications.',
    importance: Importance.high,
    priority: Priority.high,
    sound:
        (selectedSound == 'special')
            ? RawResourceAndroidNotificationSound('special_voice')
            : null,
    icon: '@drawable/ic_stat_aura_vision',
  );

  return NotificationDetails(android: androidDetails);
}

class NotificationsService {
  NotificationsService();
  static final instance = NotificationsService();
  final messaging = FirebaseMessaging.instance;
  String fcmToken = "";

  static Future<NotificationsService> init() async {
    // Register the background handler first
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permissions and setup local notifications
    await instance._requestPermission();

    // Setup local notifications for foreground use
    await _setupLocalNotifications();

    // Setup message handlers
    await instance._setupMessageHandlers();

    // Get the FCM token
    final token = await instance.messaging.getToken();

    // Subscribe to a topic channel
    if (token == null) {
      debugPrint("ERROR: FCM Token is null");
    } else {
      instance.fcmToken = token;
      if (kDebugMode) debugPrint("FCM Token: $token");
    }

    return instance;
  }

  Future<void> _requestPermission() async {
    final settings = await messaging.requestPermission();
    debugPrint('Permission status: ${settings.authorizationStatus}');
  }

  Future<void> _setupMessageHandlers() async {
    // foreground
    FirebaseMessaging.onMessage.listen((message) {
      _showNotification(message);
    });

    // background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // opened app
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleBackgroundMessage(initialMessage);
    }
  }

  void _handleBackgroundMessage(RemoteMessage message) {
    // Handle the message data appropriately for your app
    debugPrint('Handling background message: ${message.data}');
    // Navigate to specific screen or perform actions based on the message
  }
}
