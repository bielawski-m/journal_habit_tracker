import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class ProfileSelectRepository {
  Future<Map<String, dynamic>> loadProfileData() async {
    try {
      final DatabaseService databaseService = DatabaseService();
      final profileRowCount = await databaseService.getTableRowAmount(
        'profiles',
      );
      final profileRowData = await databaseService.getTableRowsList(
        Profile.fromMap,
        'profiles',
      );

      return {
        "profileRowCount": profileRowCount,
        "profileRowData": profileRowData,
      };
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: ${st as String}");
      rethrow;
    }
  }

  Future<bool> faceIDValid(Profile profile) async {
    final db = await DatabaseService().database;
    final profile_id = profile.profile_id;

    final queryResult = await db.rawQuery(
      '''SELECT profile_authentications.faceid_enabled
    FROM profile_authentications
    WHERE profile_id = ?
''',
      [profile_id],
    );

    final result = queryResult.first;
    final faceid_enabled = result['faceid_enabled'];
    if (faceid_enabled as int == 1) {
      return true;
    } else {
      return false;
    }
  }

  Future<void> deleteLocalUserData() async {
    final db = await DatabaseService().database;
    db.delete('profiles');
    // -> this also deletes all other data thanks to ON CASCADE features
    db.delete('sync_queue');
  }
}
