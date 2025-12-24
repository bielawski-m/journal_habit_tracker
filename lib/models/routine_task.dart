// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Routine_Task implements DataModel {
  final String habit_id;
  final String routine_id;
  final int task_order;

  Routine_Task({
    required this.habit_id,
    required this.routine_id,
    required this.task_order,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'habit_id': habit_id,
      'routine_id': routine_id,
      'task_order': task_order,
    };
  }

  @override
  factory Routine_Task.fromMap(Map<String, dynamic> map) {
    return Routine_Task(
      habit_id: map['habit_id'],
      routine_id: map['routine_id'],
      task_order: map['task_order'],
    );
  }
}
