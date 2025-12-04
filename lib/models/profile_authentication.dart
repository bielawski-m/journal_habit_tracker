// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Profile_Authentication implements DataModel {
  final String profile_id;
  final String password_hash;
  final String password_salt;
  final int faceid_enabled;

  Profile_Authentication({
    required this.profile_id,
    required this.password_hash,
    required this.password_salt,
    required this.faceid_enabled,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'profile_id': profile_id,
      'password_hash': password_hash,
      'password_salt': password_salt,
      'faceid_enabled': faceid_enabled,
    };
  }

  @override
  factory Profile_Authentication.fromMap(Map<String, dynamic> map) {
    return Profile_Authentication(
      profile_id: map['profile_id'],
      password_hash: map['password_hash'],
      password_salt: map['password_salt'],
      faceid_enabled: map['faceid_enabled'],
    );
  }
}
