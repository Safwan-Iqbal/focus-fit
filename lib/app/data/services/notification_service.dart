import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _postureChannel =
      AndroidNotificationChannel(
    'posture_alerts',
    'Posture Alerts',
    description: 'Notifications about changes in your posture.',
    importance: Importance.high,
    playSound: true,
  );

  // INITIALIZE
  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings);

    // Create Android notification channel
    final androidPlugin =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      _postureChannel,
    );

    // Request notification permission on Android 13+
    await androidPlugin?.requestNotificationsPermission();
  }

  // SHOW POSTURE NOTIFICATION
  static Future<void> showPostureNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'posture_alerts',
      'Posture Alerts',
      channelDescription:
          'Notifications about changes in your posture.',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      ticker: 'Posture Alert',
    );

    const NotificationDetails details =
        NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  // CANCEL ALL
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}