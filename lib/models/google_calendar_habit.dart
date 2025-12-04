// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Google_Calendar_Habit implements DataModel {
  final String habit_id;
  final String calendar_task_id;

  Google_Calendar_Habit({
    required this.habit_id,
    required this.calendar_task_id,
  });

  @override
  Map<String, Object?> toMap() {
    return {'habit_id': habit_id, 'calendar_task_id': calendar_task_id};
  }

  @override
  factory Google_Calendar_Habit.fromMap(Map<String, dynamic> map) {
    return Google_Calendar_Habit(
      habit_id: map['habit_id'],
      calendar_task_id: map['calendar_task_id'],
    );
  }
}
