// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Habit implements DataModel {
  final String habit_id;
  final String profile_id;
  final String name;
  final String habit_type;
  final int habit_length;
  final String created_timestamp;
  final String modified_timestamp;

  Habit({
    required this.habit_id,
    required this.profile_id,
    required this.name,
    required this.habit_type,
    required this.habit_length,
    required this.created_timestamp,
    required this.modified_timestamp,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'habit_id': habit_id,
      'profile_id': profile_id,
      'name': name,
      'habit_type': habit_type,
      'habit_length': habit_length,
      'created_timestamp': created_timestamp,
      'modified_timestamp': modified_timestamp,
    };
  }

  @override
  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      habit_id: map['habit_id'],
      profile_id: map['profile_id'],
      name: map['name'],
      habit_type: map['habit_type'],
      habit_length: map['habit_length'],
      created_timestamp: map['created_timestamp'],
      modified_timestamp: map['modified_timestamp'],
    );
  }
}
