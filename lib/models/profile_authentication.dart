// ignore_for_file: non_constant_identifier_names, camel_case_types

class Profile_Authentication {
  final String profile_id;
  final String password_hash;
  final String password_salt;
  final int faceid_enabled;

  const Profile_Authentication({
    required this.profile_id,
    required this.password_hash,
    required this.password_salt,
    required this.faceid_enabled,
  });
}
