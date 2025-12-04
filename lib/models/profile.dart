// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Profile implements DataModel {
  final String profile_id;
  final String name;
  final int day_begin;
  final int is_private;
  final String created_timestamp;
  final String modified_timestamp;

  Profile({
    required this.profile_id,
    required this.name,
    required this.day_begin,
    required this.is_private,
    required this.created_timestamp,
    required this.modified_timestamp,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'profile_id': profile_id,
      'name': name,
      'day_begin': day_begin,
      'is_private': is_private,
      'created_timestamp': created_timestamp,
      'modified_timestamp': modified_timestamp,
    };
  }

  @override
  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      profile_id: map['profile_id'],
      name: map['name'],
      day_begin: map['day_begin'],
      is_private: map['is_private'],
      created_timestamp: map['created_timestamp'],
      modified_timestamp: map['modified_timestamp'],
    );
  }
}
