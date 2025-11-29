// ignore_for_file: non_constant_identifier_names, camel_case_types

class Habit {
  final String habit_id;
  final String profile_id;
  final String name;
  final String habit_type;
  final int habit_length;
  final String created_timestamp;
  final String modified_timestamp;

  const Habit({
    required this.habit_id,
    required this.profile_id,
    required this.name,
    required this.habit_type,
    required this.habit_length,
    required this.created_timestamp,
    required this.modified_timestamp,
  });
}
