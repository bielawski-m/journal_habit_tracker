import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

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

  Future<int> getHabitGoal(Habit habit) async {
    final db = await DatabaseService().database;

    final completionsGoalMapQuery = await db.query(
      'habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
    int completionsGoal = int.parse(
      completionsGoalMapQuery.first['completions_goal'].toString(),
    );
    return completionsGoal;
  }

  Future<int> getWeeklyCompletions(Habit habit, DateTime date) async {
    final db = await DatabaseService().database;

    int daysSinceWeekBegun = date.weekday - DateTime.monday;

    DateTime weekBegun = DateTime(
      date.year,
      date.month,
      date.day - daysSinceWeekBegun,
    );
    String day1 = formatDate(weekBegun);
    String day2 = formatDate(weekBegun.add(const Duration(days: 1)));
    String day3 = formatDate(weekBegun.add(const Duration(days: 2)));
    String day4 = formatDate(weekBegun.add(const Duration(days: 3)));
    String day5 = formatDate(weekBegun.add(const Duration(days: 4)));
    String day6 = formatDate(weekBegun.add(const Duration(days: 5)));
    String day7 = formatDate(weekBegun.add(const Duration(days: 6)));

    //sqlite has no date feature, i have to do OR for 7 separate days for all the days
    final weeklyCompletionsMapQuery = await db.rawQuery(
      '''SELECT COUNT(*) as weeklyCompletions
        FROM entries
        WHERE entries.habit_id = ?
        AND (entries.entry_date = ?
        OR entries.entry_date = ?
        OR entries.entry_date = ?
        OR entries.entry_date = ?
        OR entries.entry_date = ?
        OR entries.entry_date = ?
        OR entries.entry_date = ?
        )
    ''',
      [habit.habit_id, day1, day2, day3, day4, day5, day6, day7],
    );

    final int weeklyCompletions = int.parse(
      weeklyCompletionsMapQuery.first['weeklyCompletions'].toString(),
    );

    return weeklyCompletions;
  }
}
