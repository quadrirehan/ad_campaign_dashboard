import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Requires the default Android app icon to display in the status bar
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Darwin is used for iOS/macOS compatibility
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(settings);

    // Request permission for Android 13+ devices
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> showAnomalyAlert(String title, String body) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'anomaly_channel',
      'Anomaly Alerts',
      channelDescription: 'Push notifications for campaign spikes and drops',
      importance: Importance.max,
      priority: Priority.high,
      color: Color(0xFF00E5FF),
      enableLights: true,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    // We use milliseconds as a unique ID so multiple alerts don't overwrite each other
    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      details,
    );
  }
}
