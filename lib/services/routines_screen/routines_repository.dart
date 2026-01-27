import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class RoutinesRepository {
  Future<List<MapEntry<Routine, bool>>> loadRoutineData(Profile profile) async {
    final db = await DatabaseService().database;
    List<MapEntry<Routine, bool>> routineData = [];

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
      Routine routine = routineList[i];

      await db.query(
        'routine_tasks',
        where: 'routine_id = ?',
        whereArgs: [routine.routine_id],
      );

      //query u sing the current date _selectedDate .formatDate() using habits_repository blablabla easy does it
      //TODO: continue once you have creating routines set up
    }

    return routineData;
  }

  String getRoutineLength(Routine routine) {
    return '';
  }
}
