import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(alert: true, badge: true, sound: true);

    FirebaseMessaging.onMessage.listen((msg) {
      // Handle foreground notifications
      print('[FCM] Foreground: ${msg.notification?.title}');
      // TODO: Show local notification using flutter_local_notifications
    });

    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      // Handle notification tap while app in background
      print('[FCM] Opened: ${msg.data}');
    });
  }

  static Future<String?> getToken() => FirebaseMessaging.instance.getToken();
}
