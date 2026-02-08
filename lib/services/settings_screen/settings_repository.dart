import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/notification.dart';
import 'package:habit_journal_tracker/models/notification_day.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/common_services/format_date.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';
import 'dart:convert';
import 'package:habit_journal_tracker/services/settings_screen/kernel_density_estimation.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:uuid/uuid.dart';

class SettingsRepository {
  Future<void> profileExport(Profile profile) async {
    final String jsonString = await _convertToJsonString(profile);
    await Clipboard.setData(ClipboardData(text: jsonString));
  }

  // https://docs.flutter.dev/data-and-backend/serialization/json -> helped understand how to use JSON with flutter/dart
  Future<String> _convertToJsonString(Profile profile) async {
    final db = await DatabaseService().database;

    final habitsMap = await db.query(
      'habits',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    List<Map<String, Object?>> entriesMap = [];
    List<Map<String, Object?>> habitDetailsMap = [];
    List<Map<String, Object?>> journalHabitQuestionsMap = [];
    List<Map<String, Object?>> journalQuestionEntriesMap = [];
    List<Map<String, Object?>> notificationsMap = [];
    List<Map<String, Object?>> notificationDaysMap = [];
    List<Map<String, Object?>> percentageHabitDetails = [];
    List<Map<String, Object?>> percentageHabitEntries = [];
    List<Map<String, Object?>> repeatingActionEntries = [];
    List<Map<String, Object?>> profileAuthenticationsMap = [];
    List<Map<String, Object?>> routinesMap = [];
    List<Map<String, Object?>> routineTasksMap = [];

    profileAuthenticationsMap = await db.query(
      'profile_authentications',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    routinesMap = await db.query(
      'routines',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    for (var habitMap in habitsMap) {
      final Habit habit = Habit.fromMap(habitMap);

      final _entriesMap = await db.query(
        'entries',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      entriesMap.addAll(_entriesMap);

      for (var entryMap in _entriesMap) {
        final Entry entry = Entry.fromMap(entryMap);

        final _journalQuestionEntries = await db.query(
          'journal_question_entries',
          where: 'entry_id = ?',
          whereArgs: [entry.entry_id],
        );
        journalQuestionEntriesMap.addAll(_journalQuestionEntries);

        if (habit.habit_type == 'repeating action') {
          final _repeatingActionEntries = await db.query(
            'repeating_action_entries',
            where: 'entry_id = ?',
            whereArgs: [entry.entry_id],
          );
          repeatingActionEntries.addAll(_repeatingActionEntries);
        }

        if (habit.habit_type == 'percentage') {
          final _percentageHabitEntries = await db.query(
            'percentage_habit_entries',
            where: 'entry_id = ?',
            whereArgs: [entry.entry_id],
          );
          percentageHabitEntries.addAll(_percentageHabitEntries);
        }
      }

      final _habitDetailsMap = await db.query(
        'habit_details',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      habitDetailsMap.addAll(_habitDetailsMap);

      if (habit.habit_type == 'journal') {
        final _journalHabitQuestionsMap = await db.query(
          'journal_habit_questions',
          where: 'habit_id = ?',
          whereArgs: [habit.habit_id],
        );
        journalHabitQuestionsMap.addAll(_journalHabitQuestionsMap);
      }

      final _notificationsMap = await db.query(
        'notifications',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      notificationsMap.addAll(_notificationsMap);

      for (var notifMap in _notificationsMap) {
        final notif = Notification.fromMap(notifMap);
        final _notificationDaysMap = await db.query(
          'notification_days',
          where: 'notification_id = ?',
          whereArgs: [notif.notification_id],
        );
        notificationDaysMap.addAll(_notificationDaysMap);
      }

      if (habit.habit_type == 'percentage') {
        final _percentageHabitDetails = await db.query(
          'percentage_habit_details',
          where: 'habit_id = ?',
          whereArgs: [habit.habit_id],
        );
        percentageHabitDetails.addAll(_percentageHabitDetails);
      }

      final _routineTasksMap = await db.query(
        'routine_tasks',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      routineTasksMap.addAll(_routineTasksMap);
    }

    final combinedJson = {
      'profiles': [profile.toMap()],
      'habits': habitsMap,
      'entries': entriesMap,
      'habit_details': habitDetailsMap,
      'journal_habit_questions': journalHabitQuestionsMap,
      'journal_question_entries': journalQuestionEntriesMap,
      'notifications': notificationsMap,
      'notification_days': notificationDaysMap,
      'percentage_habit_details': percentageHabitDetails,
      'percentage_habit_entries': percentageHabitEntries,
      'profile_authentications': profileAuthenticationsMap,
      'repeating_action_entries': repeatingActionEntries,
      'routines': routinesMap,
      'routine_tasks': routineTasksMap,
    };

    return jsonEncode(combinedJson);
  }

  Future<void> automaticNotificationSync(
    Profile profile,
    BuildContext context,
  ) async {
    final db = await DatabaseService().database;

    // for every habit
    final automaticNotifHabitIdsMapQuery = await db.rawQuery(
      '''SELECT habits.habit_id
      FROM habits, habit_details
      WHERE habits.profile_id = ?
      AND habits.habit_id = habit_details.habit_id
      AND habit_details.notifications_type = 'automatic'
      ''',
      [profile.profile_id],
    );

    if (automaticNotifHabitIdsMapQuery.isEmpty) {
      if (context.mounted) {
        ShowErrorPopup.showError(context, 'No habits to sync.');
      }
    }

    List<String> habitIds = [];
    for (int i = 0; i < automaticNotifHabitIdsMapQuery.length; i++) {
      habitIds.add(automaticNotifHabitIdsMapQuery[i]['habit_id'].toString());
    }

    for (int i = 0; i < habitIds.length; i++) {
      if (context.mounted) await _habitAutomaticNotifSync(habitIds[i], context);
    }
  }

  Future<void> _habitAutomaticNotifSync(
    String habit_id,
    BuildContext context,
  ) async {
    final db = await DatabaseService().database;

    // fetching only the last 60 days - allows user to change over time
    const days = 60;
    String sqlQuery = '';
    for (int i = 0; i < (days - 1); i++) {
      sqlQuery += ' OR entries.entry_date = ?';
    }
    List<String> sqlValues = [];
    sqlValues.add(habit_id);
    for (int i = 0; i < days; i++) {
      DateTime date = DateTime.now().subtract(Duration(days: i));
      String dateString = FormatDate().formatDate(date);

      sqlValues.add(dateString);
    }

    final entryMapQuery = await db.rawQuery(
      '''SELECT entries.entry_time_completed, entries.entry_date
      FROM entries
      WHERE entries.habit_id = ?
      AND (entries.entry_date = ?
      $sqlQuery
      )''',
      sqlValues,
    );

    if (entryMapQuery.length < 7) {
      if (context.mounted) {
        ShowErrorPopup.showError(
          context,
          'Not enough days completed to sync automatic notifications. (7 days in last 2 months required)',
        );
      }
      return;
    }

    List<int> weekAdjustedTimeCompletions = [];
    for (var entryMap in entryMapQuery) {
      String timeCompleted = entryMap['entry_time_completed'].toString();
      String dateString = entryMap['entry_date'].toString();

      int hours = int.parse(timeCompleted.substring(0, 2));
      int minutes = int.parse(timeCompleted.substring(3, 5));
      int timeInMinutes = (hours * 60) + minutes;

      // adjusting so that different days of the week are accounted for in KDE
      int day = int.parse(dateString.substring(0, 2));
      int month = int.parse(dateString.substring(3, 5));
      int year = int.parse(dateString.substring(6, 10));

      int weekdayAdjust = DateTime(year, month, day).weekday - 1;

      const minutesInADay = 1440;
      timeInMinutes += (minutesInADay * weekdayAdjust);

      weekAdjustedTimeCompletions.add(timeInMinutes);
    }

    List<double> KDEgraph = KernelDensityEstimation().KDEcalculate(
      weekAdjustedTimeCompletions,
    );

    List<(int, double)> maxValueWeekdays = [];

    double maxValue = 0;
    int maxValueSpot = 0;
    for (int i = 0; i < KDEgraph.length; i++) {
      if (KDEgraph[i] >= maxValue) {
        // >= to favour later times, lightly lesser likelihood of being notified at 12am due to bandwidth smoothing out late data
        maxValue = KDEgraph[i];
        maxValueSpot = i;
      }

      if ((i + 1) % 1440 == 0) {
        maxValueWeekdays.add((maxValueSpot, maxValue));
        maxValue = 0;
        maxValueSpot = 0;
      }
    }

    maxValueWeekdays.sort(
      (a, b) => b.$2.compareTo(a.$2),
    ); // sorts by largest double value;

    List<(int, double)> roundedMaxValueWeekdays = [];

    for (var weekday in maxValueWeekdays) {
      final int timeInMinutes = weekday.$1;

      if (timeInMinutes % 5 > 2) {
        roundedMaxValueWeekdays.add((
          timeInMinutes + (5 - timeInMinutes % 5),
          weekday.$2,
        ));
      } else {
        roundedMaxValueWeekdays.add((
          timeInMinutes - (timeInMinutes % 5),
          weekday.$2,
        ));
      }
    }

    var completionsGoalMapQuery = await db.rawQuery(
      '''SELECT habit_details.completions_goal
    FROM habit_details
    WHERE habit_details.habit_id = ?
''',
      [habit_id],
    );

    int completionsGoal = int.parse(
      completionsGoalMapQuery.first['completions_goal'].toString(),
    );
    if (completionsGoal == 0) {
      if (context.mounted) {
        ShowErrorPopup.showError(
          context,
          'Completions goal for habit invalid for automatic notifications.',
        );
      }
      return;
    }
    await db.transaction((txn) async {
      await _removePriorAutomaticNotifications(habit_id, txn);
      for (int i = 0; i < completionsGoal; i++) {
        if (context.mounted) {
          await _addAutomaticNotification(
            habit_id,
            roundedMaxValueWeekdays[i].$1,
            context,
            txn,
          );
        }
      }
      if (context.mounted) {
        ShowErrorPopup.showError(context, 'Automatic notifications synced.');
      }
    });
  }

  Future<void> _removePriorAutomaticNotifications(
    String habit_id,
    Transaction txn,
  ) async {
    var notificationServiceIdMapQuery = await txn.rawQuery(
      '''SELECT notification_days.notification_service_id
    FROM notification_days, notifications
    WHERE notification_days.notification_id = notifications.notification_id
    AND notifications.habit_id = ?
    ''',
      [habit_id],
    );
    for (int i = 0; i < notificationServiceIdMapQuery.length; i++) {
      int id = int.parse(
        notificationServiceIdMapQuery[i]['notification_service_id'].toString(),
      );

      await NotificationService().deleteNotificationId(id: id);
    }
    await txn.delete(
      'notifications',
      where: 'habit_id = ?',
      whereArgs: [habit_id],
    );
  }

  Future<void> _addAutomaticNotification(
    String habit_id,
    int timeInWeekMinutes,
    BuildContext context,
    Transaction txn,
  ) async {
    final notifUuidString = Uuid().v4();
    final notifDayUuidString = Uuid().v4();
    int timeInMinutes = timeInWeekMinutes % 1440;
    int day = timeInWeekMinutes ~/ 1440;
    String stringDay = '';

    final habitLengthMapQuery = await txn.rawQuery(
      '''SELECT habits.habit_length
    FROM habits
    WHERE habits.habit_id = ?''',
      [habit_id],
    );
    final int habitLengthInSeconds = int.parse(
      habitLengthMapQuery.first['habit_length'].toString(),
    );
    int adjustedTimeInSeconds = (timeInMinutes * 60) - habitLengthInSeconds;
    if (adjustedTimeInSeconds < 0) adjustedTimeInSeconds = 0;

    int timeInMinutesAdjusted = adjustedTimeInSeconds ~/ 60;

    int hour = timeInMinutesAdjusted ~/ 60;
    int minute = timeInMinutesAdjusted % 60;

    switch (day) {
      case 0:
        stringDay = 'Mon';
        break;

      case 1:
        stringDay = 'Tue';
        break;

      case 2:
        stringDay = 'Wed';
        break;

      case 3:
        stringDay = 'Thu';
        break;

      case 4:
        stringDay = 'Fri';
        break;

      case 5:
        stringDay = 'Sat';
        break;

      case 6:
        stringDay = 'Sun';
        break;
    }

    var newNotification = Notification(
      notification_id: notifUuidString,
      habit_id: habit_id,
      notification_type: 'automatic',
      time_of_day: timeInMinutes,
    );
    await txn.insert(
      'notifications',
      newNotification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final maximumNotificationDayIdQuery = await txn.rawQuery(
      '''SELECT MAX(notification_service_id) as maxNotifServiceId
    FROM notification_days''',
    );
    int notification_service_id = 0;
    if (maximumNotificationDayIdQuery.first['maxNotifServiceId'] != null) {
      notification_service_id = int.parse(
        maximumNotificationDayIdQuery.first['maxNotifServiceId'].toString(),
      );
    }

    var newNotificationDay = Notification_Day(
      notification_day_id: notifDayUuidString,
      notification_id: notifUuidString,
      notification_service_id: notification_service_id + 1,
      day_of_week: stringDay,
    );
    await txn.insert(
      'notification_days',
      newNotificationDay.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    final notifServiceDataMapQuery = await txn.rawQuery(
      '''SELECT profiles.is_private, habits.name
    FROM profiles, habits
    WHERE profiles.profile_id = habits.profile_id
    AND habits.habit_id = ?''',
      [habit_id],
    );
    bool profile_is_private =
        notifServiceDataMapQuery.first['is_private'].toString() == "1";

    String name = notifServiceDataMapQuery.first['name'].toString();

    DateTime now = DateTime.now();

    final int zeroIndexedNowWeekday = now.weekday - 1;

    final int daysUntilNextWeekday = (day - zeroIndexedNowWeekday + 7) % 7;
    final date = now.add(Duration(days: daysUntilNextWeekday));

    String title = '';
    String body = '';
    int year = date.year;
    int month = date.month;
    day = date.day;

    // if private, title should not reflect habit
    if (profile_is_private == false) {
      title = '\'$name\' habit starts now!';
    } else {
      title = 'A private habit starts now!';
    }
    body = 'Click to mark this habit completed!';
    // if not private, title should be habit name
    // W speed
    await NotificationService().scheduleNotificationDay(
      id: notification_service_id + 1,
      title: title,
      body: body,
      hour: hour,
      minute: minute,
      year: year,
      month: month,
      day: day,
    );
  }
}
