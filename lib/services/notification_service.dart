import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

// https://www.youtube.com/watch?v=uKz8tWbMuUw
// https://www.youtube.com/watch?v=i98p9dJ4lhI
// -> helped with implementing the basics
// https://pub.dev/packages/flutter_local_notifications
// -> as youtube tutorials were outdated, helped understand how to use notifications currently
class NotificationService {
  final notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialised = false;

  bool get isInitialised => _isInitialised;

  Future<void> initNotification() async {
    if (_isInitialised) return; // prevent re-initialization

    // https://blog.stackademic.com/how-to-detect-the-device-in-flutter-25aca541581f
    // -> some things are android-only for notifications, needed to implement so
    if (Platform.isAndroid) {
      FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
          FlutterLocalNotificationsPlugin();
      flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }

    // init timezone handling
    tz.initializeTimeZones();
    final TimezoneInfo currentTimezone =
        await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(currentTimezone.identifier));

    // prepare android init settings
    const initSettingsAndroid = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // prepare ios init settings
    const initSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // init settings
    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS,
    );

    // init plugin
    await notificationsPlugin.initialize(initSettings);
    _isInitialised = true;
  }

  NotificationDetails notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_channel_id',
        'Daily Notifications',
        channelDescription: 'Daily Notifications Channel',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
  }) async {
    if (_isInitialised == false) {
      await initNotification();
    }

    return notificationsPlugin.show(id, title, body, notificationDetails());
  }

  Future<void> scheduleNotificationDay({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required int year,
    required int month,
    required int day,
  }) async {
    var scheduledDate = tz.TZDateTime(tz.local, year, month, day, hour, minute);
    await notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> deleteNotificationId({required int id}) async {
    if (!_isInitialised) {
      await initNotification();
    }
    await notificationsPlugin.cancel(id);
  }
}
