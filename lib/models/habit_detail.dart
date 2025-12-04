// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Habit_Detail implements DataModel {
  final String habit_id;
  final int is_widgetable;
  final int is_timed;
  final int is_archived;
  final int completions_goal;
  final String notifications_type;

  Habit_Detail({
    required this.habit_id,
    required this.is_widgetable,
    required this.is_timed,
    required this.is_archived,
    required this.completions_goal,
    required this.notifications_type,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'habit_id': habit_id,
      'is_widgetable': is_widgetable,
      'is_timed': is_timed,
      'is_archived': is_archived,
      'completions_goal': completions_goal,
      'notifications_type': notifications_type,
    };
  }

  @override
  factory Habit_Detail.fromMap(Map<String, dynamic> map) {
    return Habit_Detail(
      habit_id: map['habit_id'],
      is_widgetable: map['is_widgetable'],
      is_timed: map['is_timed'],
      is_archived: map['is_archived'],
      completions_goal: map['completions_goal'],
      notifications_type: map['notifications_type'],
    );
  }
}
