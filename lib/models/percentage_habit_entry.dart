// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Percentage_Habit_Entry implements DataModel {
  final String entry_id;
  final int percentage_completed;

  Percentage_Habit_Entry({
    required this.entry_id,
    required this.percentage_completed,
  });

  @override
  Map<String, Object?> toMap() {
    return {'entry_id': entry_id, 'percentage_completed': percentage_completed};
  }

  @override
  factory Percentage_Habit_Entry.fromMap(Map<String, dynamic> map) {
    return Percentage_Habit_Entry(
      entry_id: map['entry_id'],
      percentage_completed: map['percentage_completed'],
    );
  }
}
