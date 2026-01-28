import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine_task.dart';
import 'package:habit_journal_tracker/services/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_create_repository.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';
import 'package:sqflite/sqflite.dart';

class HabitManageRepository {
  Future<int> getHabitLength(Habit habit) async {
    final db = await DatabaseService().database;
    late int habitLength;

    var mapQuery = await db.query(
      'habits',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    habitLength = int.parse(mapQuery.first['habit_length'].toString());
    return habitLength;
  }

  Future<int> getHabitCompletionsGoal(Habit habit) async {
    final db = await DatabaseService().database;
    late int habitCompletionsGoal;

    var mapQuery = await db.query(
      'habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    habitCompletionsGoal = int.parse(
      mapQuery.first['completions_goal'].toString(),
    );
    return habitCompletionsGoal;
  }

  Future<String> getNotificationType(Habit habit) async {
    final db = await DatabaseService().database;
    late String notificationType;

    var mapQuery = await db.query(
      'habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    notificationType = (mapQuery.first['notifications_type'].toString());
    return notificationType;
  }

  Future<void> deleteHabit(Habit habit) async {
    final db = await DatabaseService().database;

    await db.transaction((txn) async {
      await _routineEmptyCheck(txn, habit);

      await txn.delete(
        'habits',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
    });
  }

  Future<void> _routineEmptyCheck(Transaction txn, Habit habit) async {
    // query routine_tasks for routine_id then query routine_tasks with  said routine id to check if count is 1 (?)
    // if so, then delete the routine prior to deleting the habit as it means its the last habit in the routine
    final habitMapQuery = await txn.query(
      'routine_tasks',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    if (habitMapQuery.isEmpty) return;

    final routine_id = Routine_Task.fromMap(habitMapQuery.first).routine_id;

    final routineTaskMapQuery = await txn.rawQuery('''SELECT COUNT(*) as count
    FROM routine_tasks
    WHERE routine_id = '$routine_id'
    ''');

    final int count = int.parse(routineTaskMapQuery.first['count'].toString());
    if (count != 1) {
      return;
    }

    debugPrint('ONLY ONE IN ROUTINE, DELETED');
    await txn.delete(
      'routines',
      where: 'routine_id = ?',
      whereArgs: [routine_id],
    ); //TODO: dont work rn errors? fix dat thanks
  }

  Future<void> updateHabit(
    Habit habit,
    String name,
    String habit_type,
    int habit_length,
    int completions_goal,
    String notifications_type,
    int percentage_out_of,
    List<String> questions,
    int selected_time_in_min,
    List<String> selected_days,
  ) async {
    String Iso8601Time = DateTime.now().toIso8601String();

    try {
      final db = await DatabaseService().database;

      if (habit.habit_type != habit_type) {
        var profileMap = await db.rawQuery('''SELECT profiles.*
        FROM habits, profiles
        WHERE profiles.profile_id = habits.profile_id
        AND habits.habit_id = '${habit.habit_id}' 
        ''');

        var profile = Profile.fromMap(profileMap.first);

        await db.delete(
          'habits',
          where: 'habit_id = ?',
          whereArgs: [habit.habit_id],
        );

        await HabitCreateRepository().createHabit(
          profile,
          name,
          habit_type,
          habit_length,
          completions_goal,
          notifications_type,
          percentage_out_of,
          questions,
          selected_time_in_min,
          selected_days,
        );

        return;
      }

      // getting notifications_type to later detect if change was made to it
      var notificationsTypeMapQuery = await db.query(
        'habit_details',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
        columns: ['notifications_type'],
      );

      await db.update(
        'habits',
        {
          'name': name,
          'habit_type': habit_type,
          'habit_length': habit_length,
          'modified_timestamp': Iso8601Time,
        },
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      await db.update(
        'habit_details',
        {
          'completions_goal': completions_goal,
          'notifications_type': notifications_type,
        },
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );

      switch (habit.habit_type) {
        case 'repeating_action':
          break;

        case 'percentage':
          await _updatePercentageHabit(habit, percentage_out_of);
          break;

        case 'journal':
          await _updateJournalHabit(habit, questions);
          break;
      }

      // if the notifications_type has changed
      var oldNotificationsType =
          notificationsTypeMapQuery.first['notifications_type'];
      await _updateNotificationsType(
        habit,
        name,
        oldNotificationsType as String,
        notifications_type,
        selected_days,
        selected_time_in_min,
      );
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  Future<void> _updatePercentageHabit(
    Habit habit,
    int percentage_out_of,
  ) async {
    final db = await DatabaseService().database;

    await db.delete(
      'percentage_habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    await HabitCreateRepository().createPercentageDetails(
      habit.habit_id,
      percentage_out_of,
    );
  }

  Future<void> _updateJournalHabit(Habit habit, List<String> questions) async {
    final db = await DatabaseService().database;

    await db.delete(
      'journal_habit_questions',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    await HabitCreateRepository().createJournalDetails(
      habit.habit_id,
      questions,
      questions.length - 1,
    );
  }

  Future<bool> requiresWarning(
    Habit habit,
    String habit_type,
    int completions_goal,
    int percentage_out_of,
    List<String> questions,
  ) async {
    final db = await DatabaseService().database;

    //habit type changes
    if (habit.habit_type != habit_type) {
      return true;
    }

    //completions goal changes
    var habitDetailsMapQuery = await db.query(
      'habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    if (habitDetailsMapQuery.first['completions_goal'] != completions_goal) {
      return true;
    }

    //percentage_out_of changes
    if (habit_type == 'percentage') {
      var percentageHabitDetailsMapQuery = await db.query(
        'percentage_habit_details',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      if (percentageHabitDetailsMapQuery.first['percentage_out_of'] !=
          percentage_out_of) {
        return true;
      }
    }

    //questions change (different amount OR not the same text)
    if (habit_type == 'journal') {
      var journalHabitQuestionsMapQuery = await db.query(
        'journal_habit_questions',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
        orderBy: 'question_order ASC',
      );
      if (journalHabitQuestionsMapQuery.length != questions.length) {
        return true;
      }
      for (int i = 0; i < questions.length; i++) {
        if (journalHabitQuestionsMapQuery[i]['question_text'] != questions[i]) {
          return true;
        }
      }
    }

    return false;
  }

  Future<void> _updateNotificationsType(
    Habit habit,
    String name,
    String oldNotificationsType,
    String notifications_type,
    List<String> selected_days,
    int selected_time_in_min,
  ) async {
    final db = await DatabaseService().database;
    // deleting old notif types
    switch (oldNotificationsType) {
      case 'off':
        break;
      case 'manual':
        await _deleteManualNotifications(habit);
        break;
      case 'automatic':
        //TODO: fix when automatic notifs implemented
        break;
    }

    // getting whether the profile is private for creating notification types
    var profilesMapQuery = await db.rawQuery('''SELECT profiles.is_private
    FROM profiles, habits
    WHERE profiles.profile_id = habits.profile_id
    AND habits.habit_id = '${habit.habit_id}'
    ''');

    bool isPrivate =
        int.parse(profilesMapQuery.first['is_private'].toString()) == 1;

    // creating new notif types
    switch (notifications_type) {
      case 'off':
        break;
      case 'manual':
        await HabitCreateRepository().createManualNotifications(
          isPrivate,
          name,
          habit.habit_id,
          selected_time_in_min,
          selected_days,
        );
        break;
      case 'automatic':
        await HabitCreateRepository().createAutomaticNotifications(
          isPrivate,
          name,
          habit.habit_id,
        );
        break;
    }
  }

  Future<void> _deleteManualNotifications(Habit habit) async {
    final db = await DatabaseService().database;

    var mapQuery = await db.rawQuery(
      '''SELECT manual_notification_days.notification_service_id
    FROM manual_notification_days, manual_notifications
    WHERE manual_notification_days.notification_id = manual_notifications.notification_id
    AND manual_notifications.habit_id = '${habit.habit_id}'
    ''',
    );

    for (int i = 0; i < mapQuery.length; i++) {
      int id = int.parse(mapQuery[i]['notification_service_id'].toString());

      await NotificationService().deleteNotificationId(id: id);
    }

    await db.delete(
      'manual_notifications',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
  }

  Future<void> deleteEntries(Habit habit) async {
    final db = await DatabaseService().database;

    await db.delete(
      'entries',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
  }

  Future<TimeOfDay> getSelectedTime(Habit habit) async {
    final db = await DatabaseService().database;

    final mapQuery = await db.query(
      columns: ['time_of_day'],
      'manual_notifications',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    final int time_of_day_in_min = int.parse(
      mapQuery.first['time_of_day'].toString(),
    );

    final int hour = time_of_day_in_min ~/ 60;
    final int minute = time_of_day_in_min % 60;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<List<String>> getSelectedDays(Habit habit) async {
    final db = await DatabaseService().database;
    List<String> days = [];

    final mapQuery = await db.rawQuery(
      '''SELECT manual_notification_days.day_of_week
    FROM manual_notifications, manual_notification_days
    WHERE manual_notifications.notification_id = manual_notification_days.notification_id
    AND manual_notifications.habit_id = '${habit.habit_id}'
    ''',
    );

    for (int i = 0; i < mapQuery.length; i++) {
      days.add(mapQuery[i]['day_of_week'].toString());
    }

    return days;
  }
}
