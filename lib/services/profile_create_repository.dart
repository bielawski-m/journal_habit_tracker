import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class ProfileCreateRepository {
  void createProfile(String name, bool isPrivate) async {
    int is_private;
    if (isPrivate == true) {
      is_private = 1;
    } else {
      is_private = 0;
    }

    String Iso8601Time = DateTime.now().toIso8601String();

    try {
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
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }
}
