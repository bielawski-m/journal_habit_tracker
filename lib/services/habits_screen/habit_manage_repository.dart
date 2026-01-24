import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/journal_habit_question.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_create_repository.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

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

    await db.delete(
      'habits',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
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
          _updatePercentageHabit(habit, percentage_out_of);
          break;

        case 'journal':
          _updateJournalHabit(habit, questions);
          break;
      }

      // if the notifications_type has changed
      if (notificationsTypeMapQuery.first['notifications_type'] !=
          notifications_type) {
        // TODO: _updateNotificationsType(habit, notifications_type);
      }
      //habit type changes
      //completions goal changes
      //percentage_out_of changes
      //questions change (different amount OR not the same text)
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
    //TODO: delete then remake

    await db.update(
      'percentage_habit_details',
      {'percentage_out_of': percentage_out_of},
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
  }

  Future<void> _updateJournalHabit(Habit habit, List<String> questions) async {
    final db = await DatabaseService().database;

    await db.delete(
      'journal_habit_questions',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    // delete journal_habit_questions then remake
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
}

//GAMEPLAN
// make it so that percentage habit questions delete all the questions then remake them
// at the end of the updateHabit function there are a few comments - check on whether they're all accounted for
//  (e.g. if you were to change habit from journal to repeating_action then all questions need to be removed)
// -> this idea is also after the original AreYouSure use in habit_manage, check that out and decide whether good idea
