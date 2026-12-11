import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/habit_detail.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/models/routine_task.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:uuid/uuid.dart';

class RoutineCreateRepository {
  Future<List<Habit>> loadHabits(Profile profile) async {
    List<Habit> habitList = [];
    final db = await DatabaseService().database;

    var habitMapQuery = await db.query(
      'habits',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    for (int i = 0; i < habitMapQuery.length; i++) {
      Habit habit = Habit.fromMap(habitMapQuery[i]);

      var habitDetailsMapQuery = await db.query(
        'habit_details',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );

      // if the habit is not in a routine, add it to the list
      if (habitDetailsMapQuery.isEmpty ||
          Habit_Detail.fromMap(habitDetailsMapQuery.first).in_routine == 0) {
        habitList.add(habit);
      }
    }

    return habitList;
  }

  Future<void> createRoutine(
    Profile profile,
    String name,
    List<Habit> routineHabits,
  ) async {
    final db = await DatabaseService().database;
    String uuidString = Uuid().v4();
    String Iso8601String = DateTime.now().toIso8601String();

    var newRoutine = Routine(
      routine_id: uuidString,
      profile_id: profile.profile_id,
      name: name,
      created_timestamp: Iso8601String,
      modified_timestamp: Iso8601String,
    );

    await db.transaction((txn) async {
      await txn.insert(
        'routines',
        newRoutine.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (int i = 0; i < routineHabits.length; i++) {
        final habit = routineHabits[i];
        var newRoutineTask = Routine_Task(
          habit_id: habit.habit_id,
          routine_id: uuidString,
          task_order: i,
        );

        await txn.update(
          'habit_details',
          {'in_routine': 1},
          where: 'habit_id = ?',
          whereArgs: [habit.habit_id],
        );

        await txn.insert(
          'routine_tasks',
          newRoutineTask.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
