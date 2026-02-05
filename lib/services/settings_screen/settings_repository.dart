import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/notification.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habit_create.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habit_manage.dart';
import 'package:habit_journal_tracker/services/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/habits_screen/habits_repository.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';
import 'dart:convert';
import 'dart:math';

import 'package:habit_journal_tracker/services/settings_screen/kernel_density_estimation.dart';
import 'package:path/path.dart';

class SettingsRepository {
  Future<void> profileExport(Profile profile) async {
    final String jsonString = await _convertToJsonString(profile);
    await Clipboard.setData(ClipboardData(text: jsonString));
  }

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
    //TODO: automatic notif sync
    // get all dates, convert to minutes from from midnight to the nearest 5min
    // return error if no entries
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
      String dateString = HabitsRepository().formatDate(date);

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

    if (entryMapQuery.isEmpty) {
      return;
    }

    List<int> roundedTimeCompletions = [];
    for (var entryMap in entryMapQuery) {
      String timeCompleted = entryMap['entry_time_completed'].toString();
      String dateString = entryMap['entry_date'].toString();

      int hours = int.parse(timeCompleted.substring(0, 2));
      int minutes = int.parse(timeCompleted.substring(3, 5));
      int timeInMinutes = (hours * 60) + minutes;

      // adjusting so that different days of the week are accounted for
      int day = int.parse(dateString.substring(0, 2));
      int month = int.parse(dateString.substring(3, 5));
      int year = int.parse(dateString.substring(6, 10));

      int weekdayAdjust = DateTime(year, month, day).weekday - 1;

      const minutesInADay = 1440;
      timeInMinutes += (minutesInADay * weekdayAdjust);

      // rounding to nearest 5min
      if (timeInMinutes % 5 > 2) {
        roundedTimeCompletions.add(timeInMinutes + (5 - timeInMinutes % 5));
      } else {
        roundedTimeCompletions.add((timeInMinutes - (timeInMinutes % 5)));
      }
    }

    List<double> KDEgraph = KernelDensityEstimation().KDEcalculate(
      roundedTimeCompletions,
    );

    //TODO: separate kdegraph into 7 of 1440min, get peaks of all of these then top 4
    double maxValue = 0;
    int maxValueSpot = 0;
    for (int i = 0; i < KDEgraph.length; i++) {
      if (KDEgraph[i] > maxValue) {
        maxValue = KDEgraph[i];
        maxValueSpot = i;
      }
    }

    int weekDayCount = maxValueSpot ~/ 1440;
    int timeInMinutes = maxValueSpot % 1440;

    //TODO: get max values for all seven days, add in top 4 (1 per day) into a list of times and send itno autoNotifs

    _replaceAutomaticNotifications(habit_id);
  }

  Future<void> _replaceAutomaticNotifications(String habit_id) async {
    final db = await DatabaseService().database;

    // delete old
    var mapQuery = await db.rawQuery(
      '''SELECT notification_days.notification_service_id
    FROM notification_days, notifications
    WHERE notification_days.notification_id = notifications.notification_id
    AND notifications.habit_id = '$habit_id'
    ''',
    );
    for (int i = 0; i < mapQuery.length; i++) {
      int id = int.parse(mapQuery[i]['notification_service_id'].toString());

      await NotificationService().deleteNotificationId(id: id);
    }
    await db.delete(
      'notifications',
      where: 'habit_id = ?',
      whereArgs: [habit_id],
    );

    //add in new
    //TODO: do :p
  }
}
