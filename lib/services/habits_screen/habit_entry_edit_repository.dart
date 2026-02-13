import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/journal_question_entry.dart';
import 'package:habit_journal_tracker/models/percentage_habit_entry.dart';
import 'package:habit_journal_tracker/models/repeating_action_entry.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class HabitEntryEditRepository {
  Future<int> getPercentageOutOf(Habit habit) async {
    final db = await DatabaseService().database;
    final mapQuery = await db.query(
      'percentage_habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
    return mapQuery.first['percentage_out_of'] as int;
  }

  Future<List<String>> getJournalQuestions(Habit habit) async {
    final db = await DatabaseService().database;
    List<String> journalQuestions = [];
    final mapQuery = await db.query(
      'journal_habit_questions',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
      orderBy: 'question_order ASC',
    );
    for (int i = 0; i < mapQuery.length; i++) {
      journalQuestions.add(mapQuery[i]['question_text'] as String);
    }
    return journalQuestions;
  }

  Future<TimeOfDay> getHabitTime(Habit habit, String date) async {
    final db = await DatabaseService().database;

    var mapQuery = await db.query(
      'entries',
      where: 'habit_id = ? AND entry_date = ?',
      whereArgs: [habit.habit_id, date],
    );

    var timeString = mapQuery.first['entry_time_completed']
        .toString(); // e.g. 18:30
    var listOfTime = timeString.split(':');
    final int hour = int.parse(listOfTime[0]);
    final int minute = int.parse(listOfTime[1]);

    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> createHabitEntry(
    Habit habit,
    String date,
    TimeOfDay time,
    bool repeatYes,
    TextEditingController percentageController,
    List<TextEditingController> journalControllers,
  ) async {
    try {
      final db = await DatabaseService().database;
      var uuid = Uuid();
      String uuidString = uuid.v4();
      String Iso8601Time = DateTime.now().toIso8601String();
      String time_completed =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

      var newEntry = Entry(
        entry_id: uuidString,
        habit_id: habit.habit_id,
        entry_date: date,
        entry_time_completed: time_completed,
        created_timestamp: Iso8601Time,
        modified_timestamp: Iso8601Time,
      );

      await db.insert(
        'entries',
        newEntry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      switch (habit.habit_type) {
        case 'repeating action':
          await _createRepeatingActionHabitEntry(
            uuidString,
            habit,
            date,
            time,
            repeatYes,
          );
          break;

        case 'percentage':
          await _createPercentageHabitEntry(
            uuidString,
            habit,
            date,
            time,
            percentageController.text,
          );
          break;

        case 'journal':
          await _createJournalHabitEntry(
            uuidString,
            habit,
            date,
            time,
            journalControllers,
          );
          break;
      }
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  Future<void> _createRepeatingActionHabitEntry(
    String entry_id,
    Habit habit,
    String date,
    TimeOfDay time,
    bool repeatYes,
  ) async {
    final db = await DatabaseService().database;
    int is_completed;
    is_completed = repeatYes ? 1 : 0;
    var newRepeatingActionHabitEntry = Repeating_Action_Entry(
      entry_id: entry_id,
      habit_completed: is_completed,
    );

    await db.insert(
      'repeating_action_entries',
      newRepeatingActionHabitEntry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _createPercentageHabitEntry(
    String entry_id,
    Habit habit,
    String date,
    TimeOfDay time,
    String percentageText,
  ) async {
    final db = await DatabaseService().database;
    int percentage_completed;
    percentage_completed = int.parse(percentageText);

    var newPercentageHabitEntry = Percentage_Habit_Entry(
      entry_id: entry_id,
      percentage_completed: percentage_completed,
    );

    await db.insert(
      'percentage_habit_entries',
      newPercentageHabitEntry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _createJournalHabitEntry(
    String entry_id,
    Habit habit,
    String date,
    TimeOfDay time,
    List<TextEditingController> journalControllers,
  ) async {
    final db = await DatabaseService().database;

    List<String> questionid_list = [];
    final mapQuery = await db.query(
      'journal_habit_questions',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
      orderBy: 'question_order ASC',
    );
    for (int i = 0; i < mapQuery.length; i++) {
      questionid_list.add(mapQuery[i]['question_id'] as String);
    }

    for (int i = 0; i < questionid_list.length; i++) {
      var uuid = Uuid();
      String uuidString = uuid.v4();

      // this means journal controllers can be empty and you still get entries
      String responseText = '';
      if (i < journalControllers.length) {
        responseText = journalControllers[i].text;
      }

      var newJournalQuestionEntry = Journal_Question_Entry(
        journal_question_entry_id: uuidString,
        entry_id: entry_id,
        question_id: questionid_list[i],
        response_text: responseText,
      );

      await db.insert(
        'journal_question_entries',
        newJournalQuestionEntry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> editHabitEntry(
    Habit habit,
    String date,
    TimeOfDay time,
    bool repeatYes,
    TextEditingController percentageController,
    List<TextEditingController> journalControllers,
  ) async {
    try {
      final db = await DatabaseService().database;
      String time_completed =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      String Iso8601Time = DateTime.now().toIso8601String();

      await db.update(
        'entries',
        {
          'entry_time_completed': time_completed,
          'modified_timestamp': Iso8601Time,
        },
        where: 'habit_id = ? AND entry_date = ?',
        whereArgs: [habit.habit_id, date],
      );

      var mapQuery = await db.rawQuery(
        '''SELECT entries.entry_id
      FROM entries
      WHERE entries.habit_id = ?
      AND entry_date = ?
''',
        [habit.habit_id, date],
      );
      var entry_id = mapQuery.first['entry_id'].toString();

      switch (habit.habit_type) {
        case 'repeating action':
          await _editRepeatingActionHabitEntry(
            entry_id,
            habit,
            date,
            repeatYes,
          );
          break;

        case 'percentage':
          await _editPercentageHabitEntry(
            entry_id,
            habit,
            date,
            percentageController.text,
          );
          break;

        case 'journal':
          await _editJournalHabitEntry(
            entry_id,
            habit,
            date,
            journalControllers,
          );
          break;
      }
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  Future<void> _editRepeatingActionHabitEntry(
    String entry_id,
    Habit habit,
    String date,
    bool repeatYes,
  ) async {
    final db = await DatabaseService().database;
    int habit_completed = repeatYes ? 1 : 0;

    await db.update(
      'repeating_action_entries',
      {'habit_completed': habit_completed},
      where: 'entry_id = ?',
      whereArgs: [entry_id],
    );
  }

  Future<void> _editPercentageHabitEntry(
    String entry_id,
    Habit habit,
    String date,
    String percentageString,
  ) async {
    final db = await DatabaseService().database;
    final percentage = int.parse(percentageString);

    await db.update(
      'percentage_habit_entries',
      {'percentage_completed': percentage},
      where: 'entry_id = ?',
      whereArgs: [entry_id],
    );
  }

  Future<void> _editJournalHabitEntry(
    String entry_id,
    Habit habit,
    String date,
    List<TextEditingController> journalControllers,
  ) async {
    final db = await DatabaseService().database;

    //v3
    //get every question_id and place them into List<String>
    // iterate through the list of strings and replace response_text with journalControllres[i].text;
    List<String> question_ids = [];
    var mapQueryQuestionIds = await db.query(
      'journal_habit_questions',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
      orderBy: 'question_order ASC',
    );
    for (int i = 0; i < mapQueryQuestionIds.length; i++) {
      question_ids.add(mapQueryQuestionIds[i]['question_id'].toString());
    }

    for (int i = 0; i < journalControllers.length; i++) {
      String response_text = journalControllers[i].text;
      await db.update(
        'journal_question_entries',
        {'response_text': response_text},
        where: 'entry_id = ? AND question_id = ?',
        whereArgs: [entry_id, question_ids[i]],
      );
    }
  }

  Future<bool> hasEntry(Habit habit, String date) async {
    final db = await DatabaseService().database;
    final mapQuery = await db.query(
      'entries',
      where: 'habit_id = ? AND entry_date = ?',
      whereArgs: [habit.habit_id, date],
    );
    if (mapQuery.isNotEmpty) {
      return true;
    } else {
      return false;
    }
  }

  Future<bool> getRepeatingActionHabitCompletion(
    Habit habit,
    String date,
  ) async {
    final db = await DatabaseService().database;

    final mapQuery = await db.rawQuery(
      '''SELECT repeating_action_entries.habit_completed
    FROM entries, repeating_action_entries
    WHERE entries.entry_date = ?
    AND entries.habit_id = ?
    AND entries.entry_id = repeating_action_entries.entry_id
    ''',
      [date, habit.habit_id],
    );

    var mapQueryValue = mapQuery.first['habit_completed'];

    if (mapQueryValue == 1) {
      return true;
    } else {
      return false;
    }
  }

  Future<String> getPercentageCompletion(Habit habit, String date) async {
    final db = await DatabaseService().database;

    final mapQuery = await db.rawQuery(
      '''SELECT percentage_habit_entries.percentage_completed
      FROM entries, percentage_habit_entries
      WHERE entries.entry_date = ?
      AND entries.habit_id = ?
      AND entries.entry_id =  percentage_habit_entries.entry_id
''',
      [date, habit.habit_id],
    );

    var mapQueryValue = mapQuery.first['percentage_completed'];

    return mapQueryValue.toString();
  }

  Future<List<TextEditingController>> getJournalResponses(
    Habit habit,
    String date,
  ) async {
    final db = await DatabaseService().database;
    List<TextEditingController> list = [];

    final mapQuery = await db.rawQuery(
      '''SELECT journal_question_entries.response_text
    FROM entries, journal_question_entries
    WHERE entries.entry_date = ?
    AND entries.habit_id = ?
    AND entries.entry_id = journal_question_entries.entry_id
    ''',
      [date, habit.habit_id],
    );

    var mapQueryValues = mapQuery.toList();
    for (int i = 0; i < mapQueryValues.length; i++) {
      TextEditingController tempTextController = TextEditingController();
      tempTextController.text = (mapQueryValues[i]['response_text'].toString());
      list.add(tempTextController);
    }

    return list;
  }

  Future<void> deleteHabitEntry(Habit habit, String date) async {
    final db = await DatabaseService().database;

    await db.delete(
      'entries',
      where: 'habit_id = ? AND entry_date = ?',
      whereArgs: [habit.habit_id, date],
    );
  }
}
