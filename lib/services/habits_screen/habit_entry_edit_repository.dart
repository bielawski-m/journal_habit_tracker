import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/journal_habit_question.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqflite.dart';

class HabitEntryEditRepository {
  Future<int> getPercentage(Habit habit) async {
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
}
