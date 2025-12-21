import 'dart:ffi';

import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/profile_authentication.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';
import 'package:pointycastle/pointycastle.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import 'dart:convert';

class ProfileCreateRepository {
  void createProfile(
    String name,
    bool isPrivate,
    String? password,
    bool? useFaceId,
  ) async {
    int is_private;
    is_private = isPrivate ? 1 : 0;

    String Iso8601Time = DateTime.now().toIso8601String();

    try {
      // creating profile
      var uuid = Uuid();
      String uuidString = uuid.v4();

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

      if (is_private == 0) {
        return;
      }

      // creating profile authentication
      int faceid_enabled;
      faceid_enabled = useFaceId! ? 1 : 0;

      String password_salt = generateSalt();
      String password_hash = pbkdf2Hash(password!, password_salt);

      var newProfileAuthentication = Profile_Authentication(
        profile_id: uuidString,
        password_hash: password_hash,
        password_salt: password_salt,
        faceid_enabled: faceid_enabled,
      );

      await db.insert(
        'profile_authentications',
        newProfileAuthentication.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  //TODO reference in NEA file
  // https://ssojet.com/hashing/pbkdf2-in-dart/ -> mostly taken from here, turning salt into base64 string my own idea
  String generateSalt({int length = 16}) {
    final random = Random.secure();
    final saltBytes = Uint8List(length);
    for (int i = 0; i < length; i++) {
      saltBytes[i] = random.nextInt(256);
    }
    return base64.encode(saltBytes);
  }

  //TODO reference in NEA file
  // mostly inspired by https://mojoauth.com/hashing/pbkdf2-in-dart/, however it was outdated and i had to learn how to use the library myself
  String pbkdf2Hash(String password, String salt) {
    Uint8List saltList = Uint8List.fromList(base64Decode(salt));
    final pbkdf2 = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
    final pbkdf2Params = Pbkdf2Parameters(saltList, 100000, 32);
    pbkdf2.init(pbkdf2Params);
    final passwordBytes = Uint8List.fromList(utf8.encode(password));
    var key = pbkdf2.process(passwordBytes);
    return base64Encode(key);
  }
}
