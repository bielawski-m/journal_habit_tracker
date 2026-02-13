import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/habits_screen/habits_repository.dart';

class RoutinesRepository {
  Future<List<MapEntry<Routine, bool>>> loadRoutineData(Profile profile) async {
    final db = await DatabaseService().database;
    List<MapEntry<Routine, bool>> routineData = [];
    final currentDateString = HabitsRepository().formatDate(DateTime.now());

    var routineMapQuery = await db.query(
      'routines',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    List<Routine> routineList = [];
    for (int i = 0; i < routineMapQuery.length; i++) {
      routineList.add(Routine.fromMap(routineMapQuery[i]));
    }

    for (int i = 0; i < routineList.length; i++) {
      // get routine
      Routine routine = routineList[i];
      // get all habits in routine
      var habitEntryMapQuery = await db.rawQuery(
        '''SELECT entries.entry_id
      FROM entries, routine_tasks
      WHERE entries.habit_id = routine_tasks.habit_id
      AND routine_tasks.routine_id = ?
      AND entries.entry_date = ?
      ''',
        [routine.routine_id, currentDateString],
      );

      if (habitEntryMapQuery.isNotEmpty) {
        routineData.add(MapEntry(routine, true));
      } else {
        routineData.add(MapEntry(routine, false));
      }
    }

    return routineData;
  }

  Future<List<String>> getRoutineLengths(
    List<MapEntry<Routine, bool>> routines,
  ) async {
    final db = await DatabaseService().database;
    List<String> routineLengths = [];

    for (int i = 0; i < routines.length; i++) {
      Routine routine = routines[i].key;

      final habitsMapQuery = await db.rawQuery(
        '''SELECT SUM(habits.habit_length) as totalSeconds
      FROM habits, routine_tasks
      WHERE habits.habit_id = routine_tasks.habit_id
      AND routine_tasks.routine_id = ?
      ''',
        [routine.routine_id],
      );

      final int total = int.parse(
        habitsMapQuery.first['totalSeconds'].toString(),
      );
      final int minutes = total ~/ 60;
      final int seconds = total % 60;

      String length = '${minutes}min';
      if (seconds != 0) {
        length += ' ${seconds}s';
      }

      routineLengths.add(length);
    }

    return routineLengths;
  }
}
