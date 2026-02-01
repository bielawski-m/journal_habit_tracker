import 'package:flutter/services.dart';
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/manual_notification.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'dart:convert';

class SettingsRepository {
  Future<void> automaticNotificationSync(Profile profile) async {
    //TODO: automatic notifs
  }

  Future<void> profileExport(Profile profile) async {
    // take out everything related to profile to then export
    final String jsonString = await _convertToJsonString(profile);
    await Clipboard.setData(ClipboardData(text: jsonString));
  }

  Future<String> _convertToJsonString(Profile profile) async {
    final db = await DatabaseService().database;
    String jsonString = '';

    final habitsMap = await db.query(
      'habits',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    List<Map<String, Object?>> entriesMap = [];
    List<Map<String, Object?>> habitDetailsMap = [];
    List<Map<String, Object?>> journalHabitQuestionsMap = [];
    List<Map<String, Object?>> journalQuestionEntriesMap = [];
    List<Map<String, Object?>> manualNotificationsMap = [];
    List<Map<String, Object?>> manualNotificationDaysMap = [];
    List<Map<String, Object?>> percentageHabitDetails = [];
    List<Map<String, Object?>> percentageHabitEntries = [];
    List<Map<String, Object?>> repeatingActionEntries = [];
    List<Map<String, Object?>> profileAuthenticationsMap = [];
    List<Map<String, Object?>> routinesMap = [];
    List<Map<String, Object?>> routineTasksMap = [];

    profileAuthenticationsMap = await db.query(
      'profile_authentications',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    routinesMap = await db.query(
      'routines',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );

    for (var habitMap in habitsMap) {
      final Habit habit = Habit.fromMap(habitMap);

      final _entriesMap = await db.query(
        'entries',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      entriesMap.addAll(_entriesMap);

      for (var _entry in _entriesMap) {
        Entry entry = Entry.fromMap(_entry);

        final _journalQuestionEntries = await db.query(
          'journal_question_entries',
          where: 'entry_id = ?',
          whereArgs: [entry.entry_id],
        );
        journalQuestionEntriesMap.addAll(_journalQuestionEntries);

        if (habit.habit_type == 'repeating_action') {
          final _repeatingActionEntries = await db.query(
            'repeating_action_entries',
            where: 'entry_id = ?',
            whereArgs: [entry.entry_id],
          );
          repeatingActionEntries.addAll(_repeatingActionEntries);
        } else if (habit.habit_type == 'percentage') {
          final _percentageHabitEntries = await db.query(
            'percentage_habit_entries',
            where: 'entry_id = ?',
            whereArgs: [entry.entry_id],
          );
          percentageHabitEntries.addAll(_percentageHabitEntries);
        }
      }

      final _habitDetailsMap = await db.query(
        'habit_details',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      habitDetailsMap.addAll(_habitDetailsMap);

      if (habit.habit_type == 'journal') {
        final _journalHabitQuestionsMap = await db.query(
          'journal_habit_questions',
          where: 'habit_id = ?',
          whereArgs: [habit.habit_id],
        );
        journalHabitQuestionsMap.addAll(_journalHabitQuestionsMap);
      }

      final _manualNotificationsMap = await db.query(
        'manual_notifications',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      manualNotificationsMap.addAll(_manualNotificationsMap);

      for (var _manualNotification in _manualNotificationsMap) {
        final Manual_Notification notif = Manual_Notification.fromMap(
          _manualNotification,
        );

        final _manualNotificationDaysMap = await db.query(
          'manual_notification_days',
          where: 'notification_id = ?',
          whereArgs: [notif.notification_id],
        );
        manualNotificationDaysMap.addAll(_manualNotificationDaysMap);
      }

      if (habit.habit_type == 'percentage') {
        final _percentageHabitDetails = await db.query(
          'percentage_habit_details',
          where: 'habit_id = ?',
          whereArgs: [habit.habit_id],
        );
        percentageHabitDetails.addAll(_percentageHabitDetails);
      }

      final _routineTasksMap = await db.query(
        'routine_tasks',
        where: 'habit_id = ?',
        whereArgs: [habit.habit_id],
      );
      routineTasksMap.addAll(_routineTasksMap);
    }

    final combinedJson = {
      'profiles': profile.toMap(),
      'habits': habitsMap,
      'entries': entriesMap,
      'habit_details': habitDetailsMap,
      'journal_habit_questions': journalHabitQuestionsMap,
      'journal_question_entries': journalQuestionEntriesMap,
      'manual_notifications': manualNotificationsMap,
      'manual_notification_days': manualNotificationDaysMap,
      'percentage_habit_details': percentageHabitDetails,
      'percentage_habit_entries': percentageHabitEntries,
      'profile_authentications': profileAuthenticationsMap,
      'repeating_action_entries': repeatingActionEntries,
      'routines': routinesMap,
      'routine_tasks': routineTasksMap,
    };

    jsonString = jsonEncode(combinedJson);
    return jsonString;
  }
}
