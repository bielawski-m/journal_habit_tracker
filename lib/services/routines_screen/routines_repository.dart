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
      var habitEntryMapQuery = await db.rawQuery('''SELECT entries.entry_id
      FROM entries, routine_tasks
      WHERE entries.habit_id = routine_tasks.habit_id
      AND routine_tasks.routine_id = '${routine.routine_id}'
      AND entries.entry_date = '$currentDateString'
      ''');

      if (habitEntryMapQuery.isNotEmpty) {
        routineData.add(MapEntry(routine, true));
      } else {
        routineData.add(MapEntry(routine, false));
      }
    }

    return routineData;
  }

  Future<List<int>> getRoutineLengths(
    List<MapEntry<Routine, bool>> routines,
  ) async {
    final db = await DatabaseService().database;
    List<int> routineLengths = [];

    for (int i = 0; i < routines.length; i++) {
      //TODO: essentially sum up the total minnnutes habit length then return that for every habit in the list thjanks
      Routine routine = routines[i].key;

      final habitsMapQuery = await db.rawQuery(
        '''SELECT SUM(habits.habit_length) as totalMinutes
      FROM habits, routine_tasks
      WHERE habits.habit_id = routine_tasks.habit_id
      AND routine_tasks.routine_id = '${routine.routine_id}'
      ''',
      );

      routineLengths.add(
        int.parse(habitsMapQuery.first['totalMinutes'].toString()),
      );
    }

    return routineLengths;
  }
}
