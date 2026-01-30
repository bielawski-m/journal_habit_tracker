import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class EntriesViewRepository {
  Future<Map<String, List<Habit>>> getEntriesMap(
    List<Entry> entriesList,
  ) async {
    final db = await DatabaseService().database;
    Map<String, List<Habit>> entriesMap = {};

    for (Entry entry in entriesList) {
      var habitsMapQuery = await db.rawQuery(
        '''SELECT habits.*
      FROM habits, entries
      WHERE entries.entry_id = ?
      AND habits.habit_id = entries.habit_id
      ''',
        [entry.entry_id],
      );
      List<Habit> habits = [];
      for (var habitMapQuery in habitsMapQuery) {
        habits.add(Habit.fromMap(habitMapQuery));
      }

      for (Habit habit in habits) {
        if (entriesMap.containsKey(entry.entry_date)) {
          entriesMap[entry.entry_date]!.add(habit);
        } else {
          entriesMap[entry.entry_date] = [habit];
        }
      }
    }

    return entriesMap;
  }
}
