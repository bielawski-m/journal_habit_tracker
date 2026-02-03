import 'package:flutter/cupertino.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/profile_screen/pbkdf2_hash.dart';
import 'package:habit_journal_tracker/services/profile_screen/profile_create_repository.dart';

class ProfileEditRepository {
  void updateProfile(
    Profile profile,
    String name,
    bool isPrivate,
    String? password,
    bool? useFaceId,
  ) async {
    int is_private = isPrivate ? 1 : 0;

    String Iso8601Time = DateTime.now().toIso8601String();

    try {
      // updating profile
      String uuidString = profile.profile_id;

      final db = await DatabaseService().database;
      await db.update(
        'profiles',
        {
          'name': name,
          'is_private': is_private,
          'modified_timestamp': Iso8601Time,
        },
        where: 'profile_id = ?',
        whereArgs: [profile.profile_id],
      );

      // if the profile updates from non private to non private -> no extra change
      if (profile.is_private == 0 && is_private == 0) {
        return;
      }

      // if the profile updates from private to private -> update profile authentications
      if (profile.is_private == 1 && is_private == 1) {
        int faceid_enabled;
        faceid_enabled = useFaceId! ? 1 : 0;
        final PBKDF2 = PBKDF2_Hash();
        String password_salt = PBKDF2.generateSalt();
        String password_hash = PBKDF2.pbkdf2Hash(password!, password_salt);
        await db.update(
          'profile_authentications',
          {
            'password_hash': password_hash,
            'password_salt': password_salt,
            'faceid_enabled': faceid_enabled,
          },
          where: 'profile_id = ?',
          whereArgs: [profile.profile_id],
        );
      }

      // if the profile updates from non private to private -> create profile_authentications
      if (profile.is_private == 0 && is_private == 1) {
        ProfileCreateRepository().createProfileAuthentication(
          uuidString,
          password,
          useFaceId,
        );
      }

      // if the profile updates from private to non private -> delete profile_authentications
      if (profile.is_private == 1 && is_private == 0) {
        await db.delete(
          'profile_authentications',
          where: 'profile_id = ?',
          whereArgs: [profile.profile_id],
        );
      }

      // updating profile authentication
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  void deleteProfile(Profile profile) async {
    final db = await DatabaseService().database;
    await db.delete(
      'profiles',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );
    if (profile.is_private == 0) {
      return;
    }
    await db.delete(
      'profile_authentications',
      where: 'profile_id = ?',
      whereArgs: [profile.profile_id],
    );
    //TODO: deleting all notifications
  }
}
