// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Routine implements DataModel {
  final String routine_id;
  final String profile_id;
  final String name;
  final String created_timestamp;
  final String modified_timestamp;

  Routine({
    required this.routine_id,
    required this.profile_id,
    required this.name,
    required this.created_timestamp,
    required this.modified_timestamp,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'routine_id': routine_id,
      'profile_id': profile_id,
      'name': name,
      'created_timestamp': created_timestamp,
      'modified_timestamp': modified_timestamp,
    };
  }

  @override
  factory Routine.fromMap(Map<String, dynamic> map) {
    return Routine(
      routine_id: map['routine_id'],
      profile_id: map['profile_id'],
      name: map['name'],
      created_timestamp: map['created_timestamp'],
      modified_timestamp: map['modified_timestamp'],
    );
  }
}
