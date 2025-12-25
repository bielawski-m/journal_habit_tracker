import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/habit_detail.dart';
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
  ) async {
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
      //TODO: make habit branch (e.g. percentage_habit_detail)
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }
}
