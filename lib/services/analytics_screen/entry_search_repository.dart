import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/common_widgets/show_error_popup.dart';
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
    for (final habitCondition in selectedHabitConditions.entries) {
      final habit = habitCondition.key;
      final conditions = habitCondition.value;
      print(habit.name);
      print(conditions);

      // ALL - if sorting by 'completed or not' without having selected one
      if (conditions['entryType'] == 'completed_or_not' &&
          conditions['completed'] == null) {
        ShowErrorPopup.showError(context, '\'Completed?\' is not selected.');
        return true;
      }

      // PER - if percentageGreater/percentageLess/percentageEqual isnt a value 0-100
      if (habit.habit_type == 'percentage') {
        bool invalidPercentageConditions = false;
        final String? percentageGreaterValueString =
            conditions['percentageGreater'];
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
        final String? percentageLessValueString = conditions['percentageLess'];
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
        final String? percentageEqualValueString =
            conditions['percentageEqual'];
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

      if (habit.habit_type == 'journal') {
        // else, searches it all
        if (conditions['journalWords'] != []) {
          List<String> words = conditions['journalWords'];
          print(words);

          for (String word in words) {
            if (word.startsWith("'") == false || word.endsWith("'") == false) {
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
    Set<Habit> selectedHabits,
    Map<Habit, Map<String, dynamic>> habitConditions, //
  ) async {
    //TODO: entries list
    List<Entry> entriesList = [];

    return entriesList;
  }
}
