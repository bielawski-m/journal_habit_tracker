import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/profile_authentication.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'package:habit_journal_tracker/services/profile_screen/pbkdf2_hash.dart';

class ProfileCreateRepository {
  Future<void> createProfile(
    String name,
    bool isPrivate,
    String? password,
    bool? useFaceId,
  ) async {
    int is_private;
    is_private = isPrivate ? 1 : 0;

    String Iso8601Time = DateTime.now().toIso8601String();

    var uuid = Uuid();
    String uuidString = uuid.v4();

    try {
      _createProfile(uuidString, name, is_private, Iso8601Time);
      if (is_private == 0) {
        return;
      }
      createProfileAuthentication(uuidString, password, useFaceId);
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  Future<void> _createProfile(
    String uuidString,
    String name,
    int is_private,
    Iso8601Time,
  ) async {
    var newProfile = Profile(
      profile_id: uuidString,
      name: name,
      is_private: is_private,
      created_timestamp: Iso8601Time,
      modified_timestamp: Iso8601Time,
    );

    final db = await DatabaseService().database;
    await db.insert(
      'profiles',
      newProfile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> createProfileAuthentication(
    String uuidString,
    String? password,
    bool? useFaceId,
  ) async {
    int faceid_enabled;
    faceid_enabled = useFaceId! ? 1 : 0;
    final PBKDF2 = PBKDF2_Hash();
    String password_salt = PBKDF2.generateSalt();
    String password_hash = PBKDF2.pbkdf2Hash(password!, password_salt);

    var newProfileAuthentication = Profile_Authentication(
      profile_id: uuidString,
      password_hash: password_hash,
      password_salt: password_salt,
      faceid_enabled: faceid_enabled,
    );

    final db = await DatabaseService().database;
    await db.insert(
      'profile_authentications',
      newProfileAuthentication.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
