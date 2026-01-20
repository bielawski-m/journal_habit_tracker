// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Habit_Detail implements DataModel {
  final String habit_id;
  final int in_routine;
  final int completions_goal;
  final String notifications_type;

  Habit_Detail({
    required this.habit_id,
    required this.in_routine,
    required this.completions_goal,
    required this.notifications_type,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'habit_id': habit_id,
      'in_routine': in_routine,
      'completions_goal': completions_goal,
      'notifications_type': notifications_type,
    };
  }

  @override
  factory Habit_Detail.fromMap(Map<String, dynamic> map) {
    return Habit_Detail(
      habit_id: map['habit_id'],
      in_routine: map['in_routine'],
      completions_goal: map['completions_goal'],
      notifications_type: map['notifications_type'],
    );
  }
}
