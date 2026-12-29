import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants/app_constants.dart';
import '../models/event_model.dart';

/// Notifications for upcoming events.
///  - Flutter Local Notifications: reminders scheduled ON the phone (work offline).
///  - Firebase Cloud Messaging: server pushes (organizer announcements).
///
/// Q&A: "Why inexact alarms?" Exact alarms need a special Android permission
/// (SCHEDULE_EXACT_ALARM). A reminder 1 hour before an event does not need
/// to-the-second accuracy, so inexact keeps permissions minimal.
class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? local,
    FirebaseMessaging? fcm,
  })  : _local = local ?? FlutterLocalNotificationsPlugin(),
        _fcm = fcm ?? FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _local;
  final FirebaseMessaging _fcm;

  static const _channel = AndroidNotificationDetails(
    'event_reminders',
    'Event reminders',
    channelDescription: 'Reminders before events you registered for',
    importance: Importance.high,
    priority: Priority.high,
  );
  static const _details = NotificationDetails(
    android: _channel,
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone));

    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _fcm.requestPermission();

    // Show FCM messages that arrive while the app is open.
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      _local.show(message.hashCode & 0x7fffffff, n.title, n.body, _details);
    });
  }

  Future<String?> getFcmToken() => _fcm.getToken();

  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;

  /// Schedules "Event starts in 1 hour". Skips if that time already passed.
  Future<void> scheduleReminder(EventModel event) async {
    final when = event.startTime.subtract(AppConfig.reminderBefore);
    if (when.isBefore(DateTime.now())) return;

    await _local.zonedSchedule(
      _idFor(event.id),
      'Starting soon: ${event.title}',
      '${event.venueName} - starts in 1 hour',
      tz.TZDateTime.from(when, tz.local),
      _details,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelReminder(String eventId) => _local.cancel(_idFor(eventId));

  int _idFor(String eventId) => eventId.hashCode & 0x7fffffff;
}
