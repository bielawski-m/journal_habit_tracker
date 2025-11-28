// ignore_for_file: non_constant_identifier_names, camel_case_types

class Entry {
  final String entry_id;
  final String habit_id;
  final String created_timestamp;
  final String modified_timestamp;

  const Entry({
    required this.entry_id,
    required this.habit_id,
    required this.created_timestamp,
    required this.modified_timestamp,
  });
}
