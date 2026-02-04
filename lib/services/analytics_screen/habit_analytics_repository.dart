import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/journal_question_entry.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class HabitAnalyticsRepository {
  Future<List<Habit>> getHabits(Profile profile) async {
    List<Habit> habitsList = [];
    final db = await DatabaseService().database;

    final habitsMapQuery = await db.query(
      'habits',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );
    for (var habitMap in habitsMapQuery) {
      Habit habit = Habit.fromMap(habitMap);

      final habitEntries = await db.rawQuery(
        '''SELECT entries.*
      FROM entries
      WHERE entries.habit_id = ?''',
        [habit.habit_id],
      );

      if (habitEntries.isNotEmpty) {
        habitsList.add(habit);
      }
    }

    //TODO: cant do habits iwthout one entry

    return habitsList;
  }

  Future<int> getTotalCompletions(Habit habit) async {
    final db = await DatabaseService().database;

    int totalCompletions = 0;

    final totalCompletionMapQuery = await db.rawQuery(
      '''SELECT COUNT(*) as totalCompletion
    FROM entries
    WHERE entries.habit_id = ?
    ''',
      [habit.habit_id],
    );

    totalCompletions = int.parse(
      totalCompletionMapQuery.first['totalCompletion'].toString(),
    );

    return totalCompletions;
  }

  Future<double> getAverageValue(Habit habit) async {
    final db = await DatabaseService().database;

    double averageValue = 0.0;

    if (habit.habit_type == 'repeating action') {
      final completedCountMapQuery = await db.rawQuery(
        '''SELECT COUNT(repeating_action_entries.entry_id) as averageCount
      FROM repeating_action_entries, entries
      WHERE entries.entry_id = repeating_action_entries.entry_id
      AND entries.habit_id = ?
      AND repeating_action_entries.habit_completed = 1
      ''',
        [habit.habit_id],
      );
      final int averageCount = int.parse(
        completedCountMapQuery.first['averageCount'].toString(),
      );
      final int totalCompletions = await getTotalCompletions(habit);
      if (totalCompletions == 0) return 0;

      averageValue = (averageCount / await getTotalCompletions(habit)) * 100;
    } else if (habit.habit_type == 'percentage') {
      final percentageSumMapQuery = await db.rawQuery(
        '''SELECT SUM(percentage_habit_entries.percentage_completed) as percentageSum
        FROM entries, percentage_habit_entries
        WHERE entries.entry_id = percentage_habit_entries.entry_id
        AND entries.habit_id = ?''',
        [habit.habit_id],
      );
      final percentageOutOfMapQuery = await db.query(
        'percentage_habit_details',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );

      final int percentageSum = int.parse(
        percentageSumMapQuery.first['percentageSum'].toString(),
      );
      final int percentageOutOf = int.parse(
        percentageOutOfMapQuery.first['percentage_out_of'].toString(),
      );

      final int totalCompletions = await getTotalCompletions(habit);
      if (totalCompletions == 0) return 0;

      averageValue =
          ((percentageSum / percentageOutOf) / totalCompletions) * 100;
    } else if (habit.habit_type == 'journal') {
      final journalEntries = await db.rawQuery(
        '''SELECT journal_question_entries.*
      FROM entries, journal_question_entries
      WHERE entries.entry_id = journal_question_entries.entry_id
      AND entries.habit_id = ?''',
        [habit.habit_id],
      );
      int wordCount = 0;
      for (var journalEntry in journalEntries) {
        Journal_Question_Entry entry = Journal_Question_Entry.fromMap(
          journalEntry,
        );
        List<String> wordsInEntry = entry.response_text.split(' ');
        for (var word in wordsInEntry) {
          if (word == ' ') {
            continue;
          }
          wordCount++;
        }
      }
      final int totalCompletions = await getTotalCompletions(habit);
      averageValue = (wordCount / totalCompletions);
    }

    return averageValue;
  }

  Future<String> getAverageTime(Habit habit) async {
    final db = await DatabaseService().database;
    String averageTime = '--:--';

    final stringTimeMapQuery = await db.query(
      'entries',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
    int totalMinutes = 0;
    for (var stringTimeMap in stringTimeMapQuery) {
      final String stringTime = stringTimeMap['entry_time_completed']
          .toString();
      final int hours = int.parse(stringTime.substring(0, 2));
      final int minutes = int.parse(stringTime.substring(3, 5));
      final int dateInMinutes = (hours * 60) + minutes;
      totalMinutes += dateInMinutes;
    }

    final totalCompletions = await getTotalCompletions(habit);
    final int averageTimeInteger = totalMinutes ~/ totalCompletions;

    final int averageHour = averageTimeInteger ~/ 60;
    final int averageMin = averageTimeInteger % 60;
    averageTime =
        '${averageHour.toString().padLeft(2, '0')}:${averageMin.toString().padLeft(2, '0')}';

    return averageTime;
  }

  Future<String> getHabitSummaryText(
    Habit primaryHabit,
    Habit secondaryHabit,
  ) async {
    final db = await DatabaseService().database;
    String summaryText = '';

    // fuck difficulty, get when habit1 occurs, compare with habit 2 and 'on days you do habit 1, you have a XY% chance of doing habit 2.'

    final primaryHabitDates = await db.rawQuery(
      '''SELECT entries.entry_date as entry_date
    FROM entries
    WHERE entries.habit_id = ?''',
      [primaryHabit.habit_id],
    );
    final int primaryHabitCount = primaryHabitDates.length;

    int primaryAndSecondaryCount = 0;
    for (var habitDates in primaryHabitDates) {
      String date = habitDates['entry_date'].toString();
      final bothEntriesOccur = await db.rawQuery(
        '''SELECT entries.*
      FROM entries
      WHERE entries.entry_date = ?
      AND entries.habit_id = ?
      ''',
        [date, secondaryHabit.habit_id],
      );
      if (bothEntriesOccur.isNotEmpty) {
        primaryAndSecondaryCount++;
      }
    }

    double percentage = ((primaryAndSecondaryCount / primaryHabitCount) * 100);
    String percentageString = percentage.toStringAsFixed(1);

    summaryText =
        'On days when ${primaryHabit.name} is completed, ${secondaryHabit.name} has a $percentageString% chance of being completed.';

    return summaryText;
  }
}
