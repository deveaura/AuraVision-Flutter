import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../firebase_options.dart';
import '../../shared/data/models/notification_sound_enum.dart';
import '../constants/app_preferences.dart';
import '../utilities/globals.dart';

// Create a top-level variable for local notifications plugin
final _localNotifications = FlutterLocalNotificationsPlugin();
bool _isFlutterLocalNotificationsInitialized = false;

// Channel for Default Sound
const String defaultSoundChannelId = 'aura_vision_default_sound_channel';
const AndroidNotificationChannel defaultSoundChannel =
    AndroidNotificationChannel(
      defaultSoundChannelId,
      'AuraVision Notifications (Standard)',
      description: 'General notifications with the standard system sound.',
      sound: null,
      importance: Importance.high,
    );

// Channel for Special Sound
const String specialSoundChannelId = 'aura_vision_special_sound_channel';
const AndroidNotificationChannel specialSoundChannel =
    AndroidNotificationChannel(
      specialSoundChannelId,
      'AuraVision Notifications (Special Alert)',
      description: 'Important alerts with a special sound.',
      sound: RawResourceAndroidNotificationSound('special_voice'),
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

  final pref = await SharedPreferencesWithCache.create(
    cacheOptions: SharedPreferencesWithCacheOptions(
      allowList: AppPreferences.allowedList.toSet(),
    ),
  );

  await _showNotification(message, pref);
}

Future<void> _setupLocalNotifications([
  SharedPreferencesWithCache? pref,
]) async {
  final androidImpl =
      _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  await androidImpl?.requestNotificationsPermission(); // Request permissions

  // Create both channels
  await androidImpl?.createNotificationChannel(defaultSoundChannel);
  await androidImpl?.createNotificationChannel(specialSoundChannel);

  const initializationSettingsAndroid = AndroidInitializationSettings(
    '@drawable/ic_stat_aura_vision',
  );
  const initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  if (!_isFlutterLocalNotificationsInitialized) {
    // Initialize plugin only once
    await _localNotifications.initialize(initializationSettings);
    _isFlutterLocalNotificationsInitialized = true;
  }
}

Future<void> _showNotification(
  RemoteMessage message, [
  SharedPreferencesWithCache? pref,
]) async {
  try {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        await _getNotificationDetails(pref),
        payload: message.data.toString(),
      );
    }
  } catch (e) {
    debugPrint('Error showing notification: $e');
  }
}

Future<NotificationDetails> _getNotificationDetails(
  SharedPreferencesWithCache? pref,
) async {
  pref ??= getIt.get<SharedPreferencesWithCache>();

  final selectedSoundPreference =
      pref.getString(AppPreferences.notificationSound) ??
      NotificationSound.defaultSound.value;

  String channelIdToUse;
  AndroidNotificationSound? soundForPreOreo; // For Android < 8.0

  if (selectedSoundPreference == NotificationSound.specialSound.value) {
    channelIdToUse = specialSoundChannelId;
    soundForPreOreo = RawResourceAndroidNotificationSound('special_voice');
  } else {
    channelIdToUse = defaultSoundChannelId;
    soundForPreOreo = null; // Default system sound for pre-Oreo
  }

  // The channelName and channelDescription in AndroidNotificationDetails are more of a fallback
  // for pre-Oreo systems or if the channel ID is somehow not found (which shouldn't happen here).
  // For Android 8.0+, the properties from the actual channel (like its name and sound) will be used.
  final androidDetails = AndroidNotificationDetails(
    channelIdToUse, // CRITICAL: Use the selected channel ID
    (selectedSoundPreference == NotificationSound.specialSound.value)
        ? specialSoundChannel
            .name // Use the name from your channel definition
        : defaultSoundChannel.name,
    channelDescription:
        (selectedSoundPreference == NotificationSound.specialSound.value)
            ? specialSoundChannel
                .description // Use the description from your channel definition
            : defaultSoundChannel.description,
    importance: Importance.high, // This should align with channel's importance
    priority: Priority.high,
    sound: soundForPreOreo, // Sound for Android versions before 8.0
    icon: '@drawable/ic_stat_aura_vision',
  );

  return NotificationDetails(android: androidDetails);
}

class NotificationsService {
  final _pref = getIt.get<SharedPreferencesWithCache>();
  static final instance = NotificationsService();
  final messaging = FirebaseMessaging.instance;
  String fcmToken = "";

  static Future<NotificationsService> init() async {
    // Register the background handler first
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permissions and setup local notifications
    await instance._requestPermission();

    // Setup local notifications for foreground use
    await _setupLocalNotifications(instance._pref);

    // Setup message handlers
    await instance._setupMessageHandlers();

    // Get the FCM token
    final token = await instance.messaging.getToken();

    if (token == null) {
      debugPrint("ERROR: FCM Token is null");
    } else {
      instance.fcmToken = token;
      // if (kDebugMode)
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
      _showNotification(message, _pref);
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
