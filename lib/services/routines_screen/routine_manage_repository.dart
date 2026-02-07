import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/models/routine_task.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/routines_screen/routine_create_repository.dart';
import 'package:sqflite/sqflite.dart';

class RoutineManageRepository {
  Future<String> getRoutineName(Routine routine) async {
    final db = await DatabaseService().database;

    var routineMapQuery = await db.query(
      columns: ['name'],
      'routines',
      where: 'routine_id = ?',
      whereArgs: [routine.routine_id],
    );

    return routineMapQuery.first['name'].toString();
  }

  Future<List<Habit>> loadRoutineHabits(Routine routine) async {
    final db = await DatabaseService().database;
    List<Habit> routineHabits = [];

    var habitMapQuery = await db.rawQuery(
      '''SELECT habits.*
    FROM habits, routine_tasks
    WHERE routine_tasks.routine_id = ?
    AND habits.habit_id = routine_tasks.habit_id
    ''',
      [routine.routine_id],
    );

    for (int i = 0; i < habitMapQuery.length; i++) {
      final Habit habit = Habit.fromMap(habitMapQuery[i]);
      routineHabits.add(habit);
    }

    return routineHabits;
  }

  Future<List<Habit>> loadAvailableHabits(Routine routine) async {
    final db = await DatabaseService().database;
    List<Habit> availableHabits = [];

    var profileMapQuery = await db.rawQuery(
      '''SELECT profiles.*
    FROM profiles, routines
    WHERE routines.routine_id = ?
    AND profiles.profile_id = routines.profile_id
    ''',
      [routine.routine_id],
    );

    availableHabits = await RoutineCreateRepository().loadHabits(
      Profile.fromMap(profileMapQuery.first),
    );

    return availableHabits;
  }

  Future<void> deleteRoutine(Routine routine) async {
    final db = await DatabaseService().database;

    var habitIdMapQuery = await db.rawQuery(
      '''SELECT routine_tasks.habit_id
    FROM routine_tasks
    WHERE routine_id = ?
    ''',
      [routine.routine_id],
    );

    // get all habits in routine, set habit_details.in_routine to 0
    await db.transaction((txn) async {
      for (int i = 0; i < habitIdMapQuery.length; i++) {
        String habit_id = habitIdMapQuery[i]['habit_id'].toString();

        await txn.update(
          'habit_details',
          {'in_routine': 0},
          where: 'habit_id = ?',
          whereArgs: [habit_id],
        );
      }

      await txn.delete(
        'routines',
        where: 'routine_id = ?',
        whereArgs: [routine.routine_id],
      );
    });
  }

  Future<void> updateRoutine(
    Routine routine,
    String name,
    List<Habit> routineHabits,
    List<Habit> availableHabits,
  ) async {
    final db = await DatabaseService().database;

    await db.transaction((txn) async {
      final Iso8601String = DateTime.now().toIso8601String();

      // convert all prior routine_tasks to in_routine: 0

      for (int i = 0; i < availableHabits.length; i++) {
        await txn.update(
          'habit_details',
          {'in_routine': 0},
          where: 'habit_id = ?',
          whereArgs: [availableHabits[i].habit_id],
        );
      }

      await txn.delete(
        'routine_tasks',
        where: 'routine_id = ?',
        whereArgs: [routine.routine_id],
      );

      for (int i = 0; i < routineHabits.length; i++) {
        final Habit habit = routineHabits[i];

        var newRoutineTask = Routine_Task(
          habit_id: habit.habit_id,
          routine_id: routine.routine_id,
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

        txn.update('routines', {
          'name': name,
          'modified_timestamp': Iso8601String,
        });
      }
    });
  }
}
