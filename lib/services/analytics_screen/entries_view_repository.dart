import 'dart:ffi';

import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/habits_screen/habits_repository.dart';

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

  Map<String, List<Habit>> mergeSort(
    Map<String, List<Habit>> entries,
    String selection,
  ) {
    Map<String, List<Habit>> entriesSortedMap = {};

    // making into map of msSinceEpoch, List<Habit> for easier merge sort
    Map<int, List<Habit>> dateTimeEntriesMap = {};
    for (var stringDate in entries.keys) {
      int year = int.parse(stringDate.substring(6, 10));
      int month = int.parse(stringDate.substring(3, 5));
      int day = int.parse(stringDate.substring(0, 2));

      int dateInMsSinceEpoch = DateTime(
        year,
        month,
        day,
      ).millisecondsSinceEpoch;
      dateTimeEntriesMap.addAll({dateInMsSinceEpoch: entries[stringDate]!});
    }

    var dateTimeEntriesList = dateTimeEntriesMap.entries.toList();

    var entriesSortedList = _mergeSort(dateTimeEntriesList);

    if (selection == 'Recent') {
      entriesSortedList = entriesSortedList.reversed.toList();
    }

    for (var entry in entriesSortedList) {
      DateTime date = DateTime.fromMillisecondsSinceEpoch(entry.key);
      String dateString = HabitsRepository().formatDate(date);
      entriesSortedMap[dateString] = entry.value;
    }

    return entriesSortedMap;
  }

  List<MapEntry<int, List<Habit>>> _mergeSort(
    List<MapEntry<int, List<Habit>>> list,
  ) {
    if (list.length <= 1) return list;

    var mid = list.length ~/ 2;
    var leftHalf = list.sublist(0, mid);
    var rightHalf = list.sublist(mid, list.length);

    var sortedLeft = _mergeSort(leftHalf);
    var sortedRight = _mergeSort(rightHalf);

    return _merge(sortedLeft, sortedRight);
  }

  List<MapEntry<int, List<Habit>>> _merge(
    List<MapEntry<int, List<Habit>>> left,
    List<MapEntry<int, List<Habit>>> right,
  ) {
    List<MapEntry<int, List<Habit>>> result = [];
    int i = 0, j = 0;

    while (i < left.length && j < right.length) {
      if (left[i].key < right[i].key) {
        result.add(left[i]);
        i += 1;
      } else {
        result.add(right[j]);
        j += 1;
      }
    }

    result.addAll(left.sublist(i));
    result.addAll(right.sublist(j));

    return result;
  }
}
