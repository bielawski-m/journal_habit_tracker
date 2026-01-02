import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/habit_detail.dart';
import 'package:habit_journal_tracker/models/journal_habit_question.dart';
import 'package:habit_journal_tracker/models/manual_notification.dart';
import 'package:habit_journal_tracker/models/manual_notification_day.dart';
import 'package:habit_journal_tracker/models/percentage_habit_detail.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:uuid/uuid.dart';
import 'package:timezone/timezone.dart' as tz;

class HabitCreateRepository {
  Future<void> createHabit(
    Profile profile,
    String name,
    String habit_type,
    int habit_length,
    int is_widgetable,
    int is_timed,
    int completions_goal,
    String notifications_type,
    int percentage_out_of,
    List<String> questions,
    int selected_time_in_min,
    List<String> selected_days,
  ) async {
    //TODO: implement automatic/manual notifications
    String Iso8601Time = DateTime.now().toIso8601String();

    var uuid = Uuid();
    String uuidString = uuid.v4();

    try {
      final db = await DatabaseService().database;
      // create habit
      var newHabit = Habit(
        habit_id: uuidString,
        profile_id: profile.profile_id,
        name: name,
        habit_type: habit_type,
        habit_length: habit_length,
        created_timestamp: Iso8601Time,
        modified_timestamp: Iso8601Time,
      );
      await db.insert(
        'habits',
        newHabit.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      // create habit_details
      var newHabitDetails = Habit_Detail(
        habit_id: uuidString,
        is_widgetable: is_widgetable,
        is_timed: is_timed,
        is_archived: 0,
        completions_goal: completions_goal,
        notifications_type: notifications_type,
      );
      await db.insert(
        'habit_details',
        newHabitDetails.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      switch (habit_type) {
        case 'repeating action':
          break;

        case 'percentage':
          await _createPercentageDetails(uuidString, percentage_out_of);
          break;

        case 'journal':
          await _createJournalDetails(
            uuidString,
            questions,
            questions.length - 1,
          );
          break;

        default:
          throw ArgumentError(
            'habit_type not repeating action, percentage or journal',
          );
      }
      switch (notifications_type) {
        case 'off':
          break;

        case 'automatic':
          await _createAutomaticNotifications(profile, name, uuidString);
          break;

        case 'manual':
          await _createManualNotifications(
            profile,
            name,
            uuidString,
            selected_time_in_min,
            selected_days,
          );
          break;

        default:
          throw ArgumentError('notifications_type invalid');
      }
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  Future<void> _createAutomaticNotifications(
    Profile profile,
    String name,
    String habit_id,
  ) async {
    //TODO: set up notifications
  }

  //TODO: same notification_service_id overwrites the notifications -> make each notification have ad ifferent ntoification_servie_id omg bruh
  Future<void> _createManualNotifications(
    Profile profile,
    String name,
    String habit_id,
    int selected_time_in_min,
    List<String> selected_days,
  ) async {
    final db = await DatabaseService().database;
    var uuid = Uuid();
    var uuidString = uuid.v4();
    var newManualNotification = Manual_Notification(
      notification_id: uuidString,
      habit_id: habit_id,
      time_of_day: selected_time_in_min,
    );
    await db.insert(
      'manual_notifications',
      newManualNotification.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // query manual notification day for maximum
    final maximumNotificationDayIdQuery = await db.rawQuery(
      '''SELECT MAX(notification_service_id)
    FROM manual_notification_days''',
    );
    var notification_service_id =
        maximumNotificationDayIdQuery.first['notification_service_id'];
    if (notification_service_id != null) {
      notification_service_id = (notification_service_id as int) + 1;
    }
    notification_service_id ??= 0;

    List<String> uuidStrings = [];
    for (int i = 0; i < selected_days.length; i++) {
      int local_notification_service_id = notification_service_id as int;
      String day = selected_days[i];
      String uuidString2 = uuid.v4();
      uuidStrings.add(uuidString2);
      var newManualNotificationDay = Manual_Notification_Day(
        notification_day_id: uuidString2,
        notification_id: uuidString,
        notification_service_id: local_notification_service_id,
        day_of_week: day,
      );
      await db.insert(
        'manual_notification_days',
        newManualNotificationDay.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      local_notification_service_id++;
    }
    // for (String day in selected_days) {
    //   String uuidString2 = uuid.v4();
    //   uuidStrings.add(uuidString2);
    //   var newManualNotificationDay = Manual_Notification_Day(
    //     notification_day_id: uuidString2,
    //     notification_id: uuidString,
    //     notification_service_id: (notification_service_id as int),
    //     day_of_week: day,
    //   );
    //   await db.insert(
    //     'manual_notification_days',
    //     newManualNotificationDay.toMap(),
    //     conflictAlgorithm: ConflictAlgorithm.replace,
    //   );
    // }
    _createSystemManualNotification(
      profile,
      name,
      selected_days,
      selected_time_in_min,
      uuidStrings,
    );
  }

  //TODO: ugly spaghetti code, rewrite -> reahes noitf service schedule notif day but doesnt funciton, id for service_noitficatION-id or whatever ist called desnt increment
  Future<void> _createSystemManualNotification(
    Profile profile,
    String name,
    List<String> selected_days,
    int selected_time_in_min,
    List<String> uuidStrings,
    // selected_days matches with uuid_strings -> the day matches the string of the notification_day_id entry in manual_notification_days
  ) async {
    final db = await DatabaseService().database;
    final now = tz.TZDateTime.now(tz.local);
    // for every weekday selected:
    for (int i = 0; i < selected_days.length; i++) {
      String dayString = selected_days[i];
      String uuid = uuidStrings[i];
      // get the id from manual_notification_day
      final List<Map<String, dynamic>> idMapList = await db.rawQuery(
        '''SELECT notification_service_id
      FROM manual_notification_days
      WHERE notification_day_id = ?
      ''',
        [uuid],
      );
      final resultMap = idMapList.first;
      final notification_service_id = resultMap['notification_service_id'];
      // get appropriate next weekday for each weekday
      final int nextWeekday;
      switch (dayString) {
        case 'Mon':
          nextWeekday = DateTime.monday;
          break;
        case 'Tue':
          nextWeekday = DateTime.tuesday;
          break;
        case 'Wed':
          nextWeekday = DateTime.wednesday;
          break;
        case 'Thu':
          nextWeekday = DateTime.thursday;
          break;
        case 'Fri':
          nextWeekday = DateTime.friday;
          break;
        case 'Sat':
          nextWeekday = DateTime.saturday;
          break;
        case 'Sun':
          nextWeekday = DateTime.sunday;
          break;
        default:
          throw ArgumentError('data passed into selected_days has invalid day');
      }
      final int daysUntilNextWeekday = (nextWeekday - now.weekday + 7) % 7;
      final date = now.add(Duration(days: daysUntilNextWeekday));
      debugPrint(date.toString());
      // feed into NotificationService(),schedule_notification_day
      String title = '';
      String body = '';
      int hour = selected_time_in_min ~/ 60;
      int minute = selected_time_in_min % 60;
      int year = date.year;
      int month = date.month;
      int day = date.day;
      // if private, title should not reflect habit
      if (profile.is_private == 0) {
        title = '\'$name\' habit starts now!';
      } else {
        title = 'A private habit starts now!';
      }
      body = 'Click to mark this habit completed!';
      // if not private, title should be habit name
      // W speed
      await NotificationService().scheduleNotificationDay(
        id: notification_service_id,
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

  Future<void> _createPercentageDetails(
    String habit_id,
    int percentage_out_of,
  ) async {
    try {
      final db = await DatabaseService().database;
      var newHabitDetail = Percentage_Habit_Detail(
        habit_id: habit_id,
        percentage_out_of: percentage_out_of,
      );
      await db.insert(
        'percentage_habit_details',
        newHabitDetail.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  Future<void> _createJournalDetails(
    String habit_id,
    List<String> questions,
    int question_amount,
  ) async {
    if (question_amount == -1) {
      return;
    }
    try {
      final db = await DatabaseService().database;
      var uuid = Uuid();
      var uuidString = uuid.v4();
      var newHabitDetail = Journal_Habit_Question(
        question_id: uuidString,
        habit_id: habit_id,
        question_text: questions[question_amount],
        question_order: question_amount,
      );
      await db.insert(
        'journal_habit_questions',
        newHabitDetail.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
    _createJournalDetails(habit_id, questions, question_amount - 1);
  }
}
