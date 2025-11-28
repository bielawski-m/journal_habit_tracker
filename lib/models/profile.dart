// ignore_for_file: non_constant_identifier_names, camel_case_types

class Profile {
  final String profile_id;
  final String name;
  final int day_begin;
  final int is_private;
  final String created_timestamp;
  final String modified_timestamp;

  const Profile({
    required this.profile_id,
    required this.name,
    required this.day_begin,
    required this.is_private,
    required this.created_timestamp,
    required this.modified_timestamp,
  });
}
