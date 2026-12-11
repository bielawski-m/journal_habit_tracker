import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine_task.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_create_repository.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';
import 'package:sqflite/sqflite.dart';

class HabitManageRepository {
  Future<int> getHabitLengthIndex(Habit habit) async {
    final db = await DatabaseService().database;
    late int habitLength;
    Map<int, int> lengthToIndexMap = {
      10: 0,
      30: 1,
      60: 2,
      120: 3,
      180: 4,
      300: 5,
      480: 6,
      600: 7,
      900: 8,
      1200: 9,
      1800: 10,
      3600: 11,
    };

    var mapQuery = await db.query(
      'habits',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    habitLength = int.parse(mapQuery.first['habit_length'].toString());

    return lengthToIndexMap[habitLength] ?? 0;
  }

  Future<int> getHabitCompletionsGoal(Habit habit) async {
    final db = await DatabaseService().database;
    late int habitCompletionsGoal;

    var mapQuery = await db.query(
      'habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    habitCompletionsGoal =
        int.tryParse(
          mapQuery.firstOrNull?['completions_goal']?.toString() ?? '',
        ) ??
        0;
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

    notificationType =
        mapQuery.firstOrNull?['notifications_type']?.toString() ?? 'off';
    return notificationType;
  }

  Future<void> deleteHabit(Habit habit) async {
    final db = await DatabaseService().database;

    final notificationIdsMapQuery = await db.rawQuery(
      '''SELECT notification_days.notification_service_id as notif_id
        FROM notifications, notification_days
        WHERE notifications.habit_id = ?
        AND notification_days.notification_id = notifications.notification_id
      ''',
      [habit.habit_id],
    );
    final notificationService = NotificationService();
    for (final notifIdMapQuery in notificationIdsMapQuery) {
      final notificationId =
          int.tryParse(notifIdMapQuery['notif_id']?.toString() ?? '');
      if (notificationId == null) {
        continue;
      }
      await notificationService.deleteNotificationId(id: notificationId);
    }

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

    await txn.delete(
      'routines',
      where: 'routine_id = ?',
      whereArgs: [routine_id],
    );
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
        var profileMap = await db.rawQuery(
          '''SELECT profiles.*
        FROM habits, profiles
        WHERE profiles.profile_id = habits.profile_id
        AND habits.habit_id = ?
        ''',
          [habit.habit_id],
        );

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
          (notificationsTypeMapQuery.firstOrNull?['notifications_type']
                  as String?) ??
              '';
      await _updateNotificationsType(
        habit,
        name,
        oldNotificationsType,
        notifications_type,
        selected_days,
        selected_time_in_min,
      );
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: $st");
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
    int percentage_out_of,
    List<String> questions,
  ) async {
    final db = await DatabaseService().database;

    //habit type changes
    if (habit.habit_type != habit_type) {
      return true;
    }

    //percentage_out_of changes
    if (habit_type == 'percentage') {
      var percentageHabitDetailsMapQuery = await db.query(
        'percentage_habit_details',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      if (percentageHabitDetailsMapQuery.firstOrNull?['percentage_out_of'] !=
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

    switch (oldNotificationsType) {
      case 'off':
        break;
      case 'manual':
        await _deleteNotifications(habit);
        break;
      case 'automatic':
        await _deleteNotifications(habit);
        break;
    }

    // getting whether the profile is private for creating notification types
    var profilesMapQuery = await db.rawQuery(
      '''SELECT profiles.is_private
    FROM profiles, habits
    WHERE profiles.profile_id = habits.profile_id
    AND habits.habit_id = ?
    ''',
      [habit.habit_id],
    );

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
        // are made when the user syncs automatic notifs in settings
        break;
    }
  }

  Future<void> _deleteNotifications(Habit habit) async {
    final db = await DatabaseService().database;

    var mapQuery = await db.rawQuery(
      '''SELECT notification_days.notification_service_id
    FROM notification_days, notifications
    WHERE notification_days.notification_id = notifications.notification_id
    AND notifications.habit_id = ?
    ''',
      [habit.habit_id],
    );

    final notificationService = NotificationService();
    for (final row in mapQuery) {
      final notificationId =
          int.tryParse(row['notification_service_id']?.toString() ?? '');
      if (notificationId == null) {
        continue;
      }
      await notificationService.deleteNotificationId(id: notificationId);
    }

    await db.delete(
      'notifications',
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
      'notifications',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    final int time_of_day_in_min =
        int.tryParse(mapQuery.firstOrNull?['time_of_day']?.toString() ?? '') ??
        540;

    final int hour = time_of_day_in_min ~/ 60;
    final int minute = time_of_day_in_min % 60;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<List<String>> getSelectedDays(Habit habit) async {
    final db = await DatabaseService().database;
    List<String> days = [];

    final mapQuery = await db.rawQuery(
      '''SELECT notification_days.day_of_week
    FROM notifications, notification_days
    WHERE notifications.notification_id = notification_days.notification_id
    AND notifications.habit_id = ?
    ''',
      [habit.habit_id],
    );

    for (int i = 0; i < mapQuery.length; i++) {
      days.add(mapQuery[i]['day_of_week'].toString());
    }

    return days;
  }
}
