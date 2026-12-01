 import 'package:flutter_local_notifications/flutter_local_notifications.dart';
 
class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();
 
  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
 
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );
 
    await notificationsPlugin.initialize(
      settings: settings,
    );
  }
 
  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'campus_bulletin_channel',
      'Campus Bulletin Notifications',
      channelDescription: 'Notifications for new campus announcements',
      importance: Importance.max,
      priority: Priority.high,
    );
 
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );
 
    await notificationsPlugin.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}
 