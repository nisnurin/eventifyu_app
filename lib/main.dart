import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'app_providers.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';

/// FCM background messages are shown by the OS; this handler only needs
/// Firebase to be initialised.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  final notifications = NotificationService();
  try {
    await notifications.init();
  } catch (_) {
    // The app must still start if notification permission setup fails.
  }

  runApp(
    AppProviders(
      notifications: notifications,
      child: const EventifyUApp(),
    ),
  );
}
