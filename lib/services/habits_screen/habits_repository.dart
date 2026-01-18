import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/percentage_habit_entry.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/repeating_action_entry.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class HabitsRepository {
  Future<List<MapEntry<Habit, bool>>> loadHabitData(
    Profile profile,
    String selectedDate,
  ) async {
    try {
      List<MapEntry<Habit, bool>> habitsMap = [];
      final db = await DatabaseService().database;
      final habitData = await db.query(
        'habits',
        where: 'profile_id = ?',
        whereArgs: [profile.profile_id],
      );
      // list of habits in the profile
      var habitList = habitData.map(Habit.fromMap).toList();

      for (var habit in habitList) {
        // gives you back a variable you can query to see whether the habit is in the entries table
        final result = await db.query(
          'entries',
          where: 'habit_id = ? AND entry_date = ?',
          whereArgs: [habit.habit_id, selectedDate],
        );

        if (result.isNotEmpty) {
          habitsMap.add(MapEntry(habit, true));
        } else if (result.isEmpty) {
          habitsMap.add(MapEntry(habit, false));
        } else {
          throw ArgumentError(
            'habits_repository habit is neither empty or not empty?',
          );
        }
      }

      return habitsMap;
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
