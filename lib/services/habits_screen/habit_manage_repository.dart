import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class HabitManageRepository {
  Future<int> getHabitLength(Habit habit) async {
    final db = await DatabaseService().database;
    late int habitLength;

    var mapQuery = await db.query(
      'habits',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    habitLength = int.parse(mapQuery.first['habit_length'].toString());
    return habitLength;
  }

  Future<int> getHabitCompletionsGoal(Habit habit) async {
    final db = await DatabaseService().database;
    late int habitCompletionsGoal;

    var mapQuery = await db.query(
      'habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    habitCompletionsGoal = int.parse(
      mapQuery.first['completions_goal'].toString(),
    );
    return habitCompletionsGoal;
  }

  Future<String> getNotificationType(Habit habit) async {
    final db = await DatabaseService().database;
    late String notificationType;

    var mapQuery = await db.query(
      'habit_details',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );

    notificationType = (mapQuery.first['notifications_type'].toString());
    return notificationType;
  }

  //TODO: check if this deletes all the appropriate tables
  Future<void> deleteHabit(Habit habit) async {
    final db = await DatabaseService().database;

    await db.delete(
      'habits',
      where: 'habit_id = ?',
      whereArgs: [habit.habit_id],
    );
  }
}
