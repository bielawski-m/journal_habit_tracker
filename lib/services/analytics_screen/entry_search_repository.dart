import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class EntrySearchRepository {
  Future<List<Habit>> getHabits(Profile profile) async {
    final db = await DatabaseService().database;
    List<Habit> habitList = [];

    var habitMapQuery = await db.query(
      'habits',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    for (int i = 0; i < habitMapQuery.length; i++) {
      Habit habit = Habit.fromMap(habitMapQuery[i]);
      habitList.add(habit);
    }

    return habitList;
  }

  Future<Map<Habit, Map<String, dynamic>>> getSelectedHabitConditions(
    Set<Habit> selectedHabits,
    Map<Habit, Map<String, dynamic>> habitConditions,
  ) async {
    Map<Habit, Map<String, dynamic>> selectedHabitConditions = {};

    for (final habit in selectedHabits) {
      final habitCondition = habitConditions[habit];
      if (habitCondition == null) continue;

      selectedHabitConditions[habit] = habitCondition;
    }

    return selectedHabitConditions;
  }

  bool errorCheck(
    BuildContext context,
    Map<Habit, Map<String, dynamic>> selectedHabitConditions,
  ) {
    if (selectedHabitConditions.isEmpty) {
      ShowErrorPopup.showError(context, 'No habits selected.');
      return true;
    }

    for (final habitCondition in selectedHabitConditions.entries) {
      final habit = habitCondition.key;
      final conditions = habitCondition.value;

      if (conditions['entryType'] == 'completed_or_not' &&
          conditions['completed'] == null) {
        ShowErrorPopup.showError(context, '\'Completed?\' is not selected.');
        return true;
      }

      // PER - if percentageGreater/percentageLess/percentageEqual isnt a value 0-100 or if percentage conditions is selected without any percentage conditions being selected
      if (habit.habit_type == 'percentage') {
        bool invalidPercentageConditions = false;
        final String? percentageGreaterValueString =
            conditions['percentageGreater'];
        final String? percentageLessValueString = conditions['percentageLess'];
        final String? percentageEqualValueString =
            conditions['percentageEqual'];

        if (conditions['entryType'] == 'percentage_conditions' &&
            percentageGreaterValueString == null &&
            percentageLessValueString == null &&
            percentageEqualValueString == null) {
          invalidPercentageConditions = true;
        }

        //if percentage greater is selected
        if (percentageGreaterValueString != null) {
          final int? percentageGreaterValue = int.tryParse(
            percentageGreaterValueString,
          );
          if (percentageGreaterValue == null ||
              percentageGreaterValue > 100 ||
              percentageGreaterValue < 0) {
            invalidPercentageConditions = true;
          }
        }

        //if percentage less is selected
        if (percentageLessValueString != null) {
          final int? percentageLessValue = int.tryParse(
            percentageLessValueString,
          );
          if (percentageLessValue == null ||
              percentageLessValue > 100 ||
              percentageLessValue < 0) {
            invalidPercentageConditions = true;
          }
        }

        //if percentage equal to is selected
        if (percentageEqualValueString != null) {
          final int? percentageEqualValue = int.tryParse(
            percentageEqualValueString,
          );
          if (percentageEqualValue == null ||
              percentageEqualValue > 100 ||
              percentageEqualValue < 0) {
            invalidPercentageConditions = true;
          }
        }

        if (invalidPercentageConditions == true) {
          ShowErrorPopup.showError(context, 'Invalid percentage conditions.');
          return true;
        }
      }

      // JOU - if the journal entry search provided doesn't start/end with quotation marks, or the quotation marks have nothing inbetween
      if (habit.habit_type == 'journal') {
        final List<String> journalWords = conditions['journalWords'];
        if (journalWords.isNotEmpty) {
          for (String word in journalWords) {
            if (word.startsWith("'") == false ||
                word.endsWith("'") == false ||
                word.length <= 2) {
              ShowErrorPopup.showError(
                context,
                'Invalid journal entry search.',
              );
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  Future<List<Entry>> getEntriesList(
    Profile profile,
    Map<Habit, Map<String, dynamic>> selectedHabitConditions,
  ) async {
    final db = await DatabaseService().database;
    List<Entry> entriesList = [];

    for (var key in selectedHabitConditions.keys) {
      Habit habit = key;
      Map<String, dynamic>? conditions = selectedHabitConditions[key];
      List<Map<String, Object?>> entriesMapQuery = [];

      if (conditions!['entryType'] == 'all') {
        entriesMapQuery = await db.query(
          'entries',
          where: 'habit_id = ?',
          whereArgs: [habit.habit_id],
        );
      } else {
        // entry type isnt all - specific queries
        switch (habit.habit_type) {
          case 'repeating action':
            entriesMapQuery = await _getRepeatingActionEntries(
              habit,
              conditions,
            );
            break;

          case 'percentage':
            entriesMapQuery = await _getPercentageEntries(habit, conditions);
            break;

          case 'journal':
            entriesMapQuery = await _getJournalEntries(habit, conditions);
            break;
        }
      }

      for (var entryMap in entriesMapQuery) {
        Entry entry = Entry.fromMap(entryMap);
        entriesList.add(entry);
      }
    }

    return entriesList;
  }

  Future<List<Map<String, Object?>>> _getRepeatingActionEntries(
    Habit habit,
    Map<String, dynamic>? conditions,
  ) async {
    final db = await DatabaseService().database;

    String condition = '';
    if (conditions!['completed'] == true) {
      condition = '1';
    } else {
      condition = '0';
    }

    var entriesMapQuery = await db.rawQuery(
      '''SELECT entries.*
      FROM entries, repeating_action_entries
      WHERE entries.habit_id = ?
      AND entries.entry_id = repeating_action_entries.entry_id
      AND repeating_action_entries.habit_completed = ?
      ''',
      [habit.habit_id, condition],
    );

    return entriesMapQuery;
  }

  Future<List<Map<String, Object?>>> _getPercentageEntries(
    Habit habit,
    Map<String, dynamic>? conditions,
  ) async {
    List<Map<String, Object?>> entriesMapQuery = [];

    final db = await DatabaseService().database;
    var percentageMapQuery = await db.query(
      columns: ['percentage_out_of'],
      'percentage_habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
    int percentage_out_of =
        int.tryParse(
          percentageMapQuery.firstOrNull?['percentage_out_of']?.toString() ??
              '',
        ) ??
        0;

    // x < entry < y
    if (conditions!['percentageLess'] != null &&
        conditions['percentageGreater'] != null) {
      int lessThanRaw = int.parse(conditions['percentageLess']);
      int greaterThanRaw = int.parse(conditions['percentageGreater']);

      int lessThan = (percentage_out_of * (lessThanRaw / 100)).round();
      int greaterThan = (percentage_out_of * (greaterThanRaw / 100)).round();

      entriesMapQuery = await db.rawQuery(
        '''SELECT entries.*
            FROM entries, percentage_habit_entries
            WHERE entries.habit_id = ?
            AND entries.entry_id = percentage_habit_entries.entry_id
            AND percentage_habit_entries.percentage_completed < ?
            AND percentage_habit_entries.percentage_completed > ?
      ''',
        [habit.habit_id, lessThan, greaterThan],
      );
    }
    //  x < entry
    else if (conditions['percentageLess'] != null) {
      int lessThanRaw = int.parse(conditions['percentageLess']);

      int lessThan = (percentage_out_of * (lessThanRaw / 100)).round();

      entriesMapQuery = await db.rawQuery(
        '''SELECT entries.*
      FROM entries, percentage_habit_entries
      WHERE entries.habit_id = ?
      AND entries.entry_id = percentage_habit_entries.entry_id
      AND percentage_habit_entries.percentage_completed < ?
''',
        [habit.habit_id, lessThan],
      );
    }
    // entry < y
    else if (conditions['percentageGreater'] != null) {
      int greaterThanRaw = int.parse(conditions['percentageGreater']);

      int greaterThan = (percentage_out_of * (greaterThanRaw / 100)).round();

      entriesMapQuery = await db.rawQuery(
        '''SELECT entries.*
      FROM entries, percentage_habit_entries
      WHERE entries.habit_id = ?
      AND entries.entry_id = percentage_habit_entries.entry_id
      AND percentage_habit_entries.percentage_completed > ?
''',
        [habit.habit_id, greaterThan],
      );
    }
    // entry = z
    else {
      int equalToRaw = int.parse((conditions['percentageEqual']));

      int equalTo = (percentage_out_of * (equalToRaw / 100)).round();

      entriesMapQuery = await db.rawQuery(
        '''SELECT entries.*
      FROM entries, percentage_habit_entries
      WHERE entries.habit_id = ?
      AND entries.entry_id = percentage_habit_entries.entry_id
      AND percentage_habit_entries.percentage_completed = ?
''',
        [habit.habit_id, equalTo],
      );
    }

    return entriesMapQuery;
  }

  Future<List<Map<String, Object?>>> _getJournalEntries(
    Habit habit,
    Map<String, dynamic>? conditions,
  ) async {
    List<Map<String, Object?>> entriesMapQuery = [];
    final db = await DatabaseService().database;

    List<String> words = conditions!['journalWords'];

    String SQLQueryAddition = '';
    List<String> SQLTextAddition = [habit.habit_id];
    for (int i = 0; i < words.length; i++) {
      String validWord = words[i].substring(1, words[i].length - 1);
      SQLQueryAddition += 'AND response_text like ?';
      SQLTextAddition.add('%$validWord%');
    }

    entriesMapQuery = await db.rawQuery('''SELECT DISTINCT entries.*
    FROM entries, journal_question_entries
    WHERE entries.habit_id = ?
    AND entries.entry_id = journal_question_entries.entry_id
    $SQLQueryAddition
''', SQLTextAddition);
    return entriesMapQuery;
  }
}
