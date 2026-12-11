import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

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
    if (!_isInitialised) {
      await initNotification();
    }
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

  Future<void> cancelOrphanedNotifications() async {
    if (!_isInitialised) {
      await initNotification();
    }
    final db = await DatabaseService().database;
    final rows = await db.query(
      'notification_days',
      columns: ['notification_service_id'],
    );
    final validIds = rows
        .map((row) => row['notification_service_id'] as int)
        .toSet();
    final pending = await notificationsPlugin.pendingNotificationRequests();
    for (final request in pending) {
      if (!validIds.contains(request.id)) {
        await notificationsPlugin.cancel(request.id);
      }
    }
  }

  Future<void> scheduleProfileNotifications(Set<String> profileIds) async {
    if (!_isInitialised) {
      await initNotification();
    }
    final db = await DatabaseService().database;
    final placeholders = profileIds.map((_) => '?').join(',');
    final rows = await db.rawQuery('''
      SELECT notification_days.notification_service_id, notification_days.day_of_week,
      notifications.time_of_day, habits.name, profiles.is_private
      FROM notification_days, notifications, habits, profiles
      WHERE notification_days.notification_id = notifications.notification_id
      AND notifications.habit_id = habits.habit_id
      AND habits.profile_id = profiles.profile_id
      AND profiles.profile_id IN ($placeholders)''', profileIds.toList());

    final now = DateTime.now();
    for (final row in rows) {
      final dayString = row['day_of_week']?.toString() ?? '';
      final weekday = switch (dayString) {
        'Mon' => DateTime.monday,
        'Tue' => DateTime.tuesday,
        'Wed' => DateTime.wednesday,
        'Thu' => DateTime.thursday,
        'Fri' => DateTime.friday,
        'Sat' => DateTime.saturday,
        'Sun' => DateTime.sunday,
        _ => 0,
      };
      if (weekday == 0) {
        continue;
      }
      final timeInMinutes = (row['time_of_day'] as num?)?.toInt() ?? 0;
      final daysUntil = (weekday - now.weekday + 7) % 7;
      final date = now.add(Duration(days: daysUntil));
      final isPrivate = row['is_private'] == 1;
      final name = row['name']?.toString() ?? '';
      final title = isPrivate
          ? 'A private habit starts now!'
          : '\'$name\' habit starts now!';
      await scheduleNotificationDay(
        id: row['notification_service_id'] as int,
        title: title,
        body: 'Click to mark this habit completed!',
        hour: timeInMinutes ~/ 60,
        minute: timeInMinutes % 60,
        year: date.year,
        month: date.month,
        day: date.day,
      );
    }
  }

  Future<void> deleteNotificationId({required int id}) async {
    if (!_isInitialised) {
      await initNotification();
    }
    await notificationsPlugin.cancel(id);
  }
}
