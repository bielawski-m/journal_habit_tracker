// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Repeating_Action_Entry implements DataModel {
  final String entry_id;
  final int habit_completed;

  Repeating_Action_Entry({
    required this.entry_id,
    required this.habit_completed,
  });

  @override
  Map<String, Object?> toMap() {
    return {'entry_id': entry_id, 'habit_completed': habit_completed};
  }

  @override
  factory Repeating_Action_Entry.fromMap(Map<String, dynamic> map) {
    return Repeating_Action_Entry(
      entry_id: map['entry_id'],
      habit_completed: map['habit_completed'],
    );
  }
}
