// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Entry implements DataModel {
  final String entry_id;
  final String habit_id;
  final String entry_date;
  final String entry_time_completed;
  final String created_timestamp;
  final String modified_timestamp;

  Entry({
    required this.entry_id,
    required this.habit_id,
    required this.entry_date,
    required this.entry_time_completed,
    required this.created_timestamp,
    required this.modified_timestamp,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'entry_id': entry_id,
      'habit_id': habit_id,
      'entry_date': entry_date,
      'entry_time_completed': entry_time_completed,
      'created_timestamp': created_timestamp,
      'modified_timestamp': modified_timestamp,
    };
  }

  @override
  factory Entry.fromMap(Map<String, dynamic> map) {
    return Entry(
      entry_id: map['entry_id'],
      habit_id: map['habit_id'],
      entry_date: map['entry_date'], // '15/01/2026'
      entry_time_completed: map['entry_time_completed'],
      created_timestamp: map['created_timestamp'],
      modified_timestamp: map['modified_timestamp'],
    );
  }
}
