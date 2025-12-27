import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/habit_detail.dart';
import 'package:habit_journal_tracker/models/journal_habit_question.dart';
import 'package:habit_journal_tracker/models/manual_notification.dart';
import 'package:habit_journal_tracker/models/manual_notification_day.dart';
import 'package:habit_journal_tracker/models/percentage_habit_detail.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:uuid/uuid.dart';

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
          _createPercentageDetails(uuidString, percentage_out_of);
          break;

        case 'journal':
          _createJournalDetails(uuidString, questions, questions.length - 1);
          break;

        default:
          throw ArgumentError(
            'habit_type not repeating action, percentage or journal',
          );
      }
      switch (notifications_type) {
        case 'automatic':
          _createAutomaticNotifications(uuidString);
          break;

        case 'manual':
          _createManualNotifications(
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

  void _createAutomaticNotifications(String habit_id) async {
    //TODO: set up notifications - videos to help
    // -> https://www.youtube.com/watch?v=uKz8tWbMuUw
    // -> https://www.youtube.com/watch?v=YfEn4XIll3k
  }

  void _createManualNotifications(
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

    for (String day in selected_days) {
      var uuidString2 = uuid.v4();
      var newManualNotificationDay = Manual_Notification_Day(
        notification_day_id: uuidString2,
        notification_id: uuidString,
        day_of_week: day,
      );
      await db.insert(
        'manual_notification_days',
        newManualNotificationDay.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  void _createPercentageDetails(String habit_id, int percentage_out_of) async {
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

  void _createJournalDetails(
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
