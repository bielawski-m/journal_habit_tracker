import 'dart:collection';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class RoutineSessionRepository {
  Future<Queue<MapEntry<Habit, int>>> getHabitQueue(Routine routine) async {
    Queue<MapEntry<Habit, int>> habitQueue = Queue();
    final db = await DatabaseService().database;

    var routineTaskQuery = await db.query(
      'routine_tasks',
      where: 'routine_id = ?',
      whereArgs: [routine.routine_id],
      orderBy: 'task_order ASC',
    );

    var habitQuery = await db.rawQuery('''SELECT habits.*
    FROM habits, routine_tasks
    WHERE routine_tasks.routine_id = '${routine.routine_id}'
    AND habits.habit_id = routine_tasks.habit_id
    ORDER BY routine_tasks.task_order ASC
    ''');

    for (int i = 0; i < habitQuery.length; i++) {
      Habit habit = Habit.fromMap(habitQuery[i]);
      habitQueue.add(MapEntry(habit, habit.habit_length));
    }

    return habitQueue;
  }
}

//TODO: significantly change habit times to be like 30s, 1min, 2min, 5min, 10min, 15min, 30min, 1h
// 12 options
/*
1 10s
2 30s
3 1min
4 2min
5 3min
6 5min
7 8min
8 10min
9 15min
10 20min
11 30min
12 60min
*/
