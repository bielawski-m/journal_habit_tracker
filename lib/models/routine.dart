// ignore_for_file: non_constant_identifier_names

class Routine {
  final String routine_id;
  final String profile_id;
  final String name;
  final String created_timestamp;
  final String modified_timestamp;

  const Routine({
    required this.routine_id,
    required this.profile_id,
    required this.name,
    required this.created_timestamp,
    required this.modified_timestamp,
  });
}
