import 'dart:collection';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/habits_screen/habits_repository.dart';

class RoutineSessionRepository {
  Future<Queue<MapEntry<Habit, int>>> getHabitQueue(Routine routine) async {
    Queue<MapEntry<Habit, int>> habitQueue = Queue();
    final db = await DatabaseService().database;

    var habitQuery = await db.rawQuery(
      '''SELECT habits.*
    FROM habits, routine_tasks
    WHERE routine_tasks.routine_id = ?
    AND habits.habit_id = routine_tasks.habit_id
    ORDER BY routine_tasks.task_order ASC
    ''',
      [routine.routine_id],
    );

    for (int i = 0; i < habitQuery.length; i++) {
      Habit habit = Habit.fromMap(habitQuery[i]);
      habitQueue.add(MapEntry(habit, habit.habit_length));
    }

    return habitQueue;
  }

  String getDate() {
    final now = DateTime.now();
    String date = HabitsRepository().formatDate(now);
    return date;
  }
}
