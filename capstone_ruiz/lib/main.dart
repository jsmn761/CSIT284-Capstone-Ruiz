 
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
 
import 'firebase_options.dart';
import 'screens/announcement_screen.dart';
import 'services/notification_service.dart';
 
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
 
  debugPrint('Background message received: ${message.messageId}');
}
 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
 
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
  await NotificationService.initialize();
}
 
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    FirebaseMessaging.onBackgroundMessage(
      _firebaseMessagingBackgroundHandler,
    );
 
    final messaging = FirebaseMessaging.instance;
 
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
 
    debugPrint(
      'Notification permission: ${settings.authorizationStatus}',
    );
 
    final token = await messaging.getToken();
    debugPrint('FCM Token: $token');
 
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (message.notification != null) {
    NotificationService.showNotification(
      title: message.notification!.title ?? 'Campus Bulletin',
      body: message.notification!.body ?? 'A new announcement is available.',
     );
     }
     });
 
 
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      debugPrint('FCM Token refreshed: $newToken');
    });
  }
 
  runApp(const CampusBulletinApp());
}
 
class CampusBulletinApp extends StatelessWidget {
  const CampusBulletinApp({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Bulletin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF800000),
        ),
      ),
      home: const AnnouncementScreen(),
    );
  }
}