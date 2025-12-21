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

  void openProfile(Profile profile) {
    if (profile.is_private == 0) {
      //
      return;
    }
  }
}
