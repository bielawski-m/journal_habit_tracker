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
    /* logic v2:
      here we're loading in habit data when a user enters a new screen, if something is completed then we should simply return habit with true, if not then habit with false -> this is way overcomplicated
    */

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

    // X make this return list<mapentry<habit, bool>>
    // X get all habits for the profile
    // X after getting all habits, iterate through them
    // use habit_id on entries within entry_date to see if theyre there
    // if not, add them
    // if so, check further (e.g. percentage_habit_entries) and see if theyre completed - and if so - the percentages
    //   try {
    //     List<MapEntry<Habit, bool>> habitsMap = [];
    //     final db = await DatabaseService().database;
    //     final habitData = await db.query(
    //       'habits',
    //       where: 'profile_id = ?',
    //       whereArgs: [profile.profile_id],
    //     );
    //     var habitList = habitData.map(Habit.fromMap).toList();

    //     for (var habit in habitList) {
    //       // gives you back a variable you can query to see whether the habit is in the entries table
    //       final result = await db.query(
    //         'entries',
    //         where: 'habit_id = ? AND entry_date = ?',
    //         whereArgs: [habit.habit_id, selectedDate],
    //       );

    //       if (result.isEmpty) {
    //         await _createHabitData(habit, selectedDate);
    //         continue;
    //       } else {
    //         // investigate into habit-type-specific-entries, see if theyre completed or not
    //         //TODO: complete when you actually have functioning habit data creation
    //       }
    //     }

    //     //Future<List<MapEntry<Habit, bool>>> _loadHabits(String selectedDate) async {
    //     // final data = await _repository.loadHabitData(profile);
    //     // List<MapEntry<Habit, bool>> habitsMap = [];
    //     // debugPrint(data.isEmpty.toString());
    //     // for (int i = 0; i < data.length; i++) {
    //     //   var currentHabit = data[i];
    //     //   debugPrint(currentHabit.name);
    //     //   habitsMap.add((currentHabit, /* TODO: call habit_id on entries and find if there is an entryfor today */));
    //   } catch (e, st) {
    //     debugPrint("error: $e");
    //     debugPrint("error: ${st as String}");
    //     rethrow;
    //   }
    // }

    // Future<void> _createHabitData(Habit habit, selectedDate) async {
    //   final db = await DatabaseService().database;
    //   var uuidString = Uuid.v4();
    //   String Iso8601Time = DateTime.now().toIso8601String();

    //   var newEntry = Entry(
    //     entry_id: uuidString,
    //     habit_id: habit.habit_id,
    //     entry_date: selectedDate,
    //     created_timestamp: Iso8601Time,
    //     modified_timestamp: Iso8601Time,
    //   );

    //   await db.insert(
    //     'entries',
    //     newEntry.toMap(),
    //     conflictAlgorithm: ConflictAlgorithm.replace,
    //   );
    //   // 'repeating action' 'percentage' 'journal'
    //   if (habit.habit_type == 'repeating action') {
    //     var newRepeatingActionHabitEntry = Repeating_Action_Entry(
    //       entry_id: uuidString,
    //       habit_completed: 0,
    //     );
    //     db.insert(
    //       'repeating_action_entries',
    //       newRepeatingActionHabitEntry.toMap(),
    //       conflictAlgorithm: ConflictAlgorithm.replace,
    //     );
    //   } else if (habit.habit_type == 'percentage') {
    //     var newPercentageHabitEntry = Percentage_Habit_Entry(
    //       entry_id: uuidString,
    //       percentage_completed: -1,
    //     );
    //     db.insert(
    //       'percentage_habit_entries',
    //       newPercentageHabitEntry.toMap(),
    //       conflictAlgorithm: ConflictAlgorithm.replace,
    //     );
    //   } else if (habit.habit_type == 'journal') {
    //     //TODO: go through every journal question in the entry and give them all empty entries
    //     // is there a better way to do this than this? it would likely be better to take all possible habits and give them entries if the user chooses to click on it rather
    //     // than making -1 entries for percentage habits n whatnot
    //     var newJournalHabitEntry =
    //         0; // do this though if you choose to keep doing this method
    //   } else {
    //     throw ArgumentError(
    //       'HABIT REPOSITORY MAKING HABIT ENTRIES DOESNT FUNCTION',
    //     );
    //   }
  }
}
