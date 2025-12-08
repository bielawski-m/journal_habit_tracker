import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:sqflite/sqflite.dart';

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

  // Future<void> addDummyProfileData() async {
  //   final db = await DatabaseService().database;
  //   var jerry = Profile(
  //     profile_id: '1',
  //     name: 'jerry8',
  //     day_begin: 0,
  //     is_private: 0,
  //     created_timestamp: DateTime.now().toIso8601String(),
  //     modified_timestamp: DateTime.now().toIso8601String(),
  //   );
  //   var barry = Profile(
  //     profile_id: '2',
  //     name: 'barry9',
  //     day_begin: 0,
  //     is_private: 0,
  //     created_timestamp: DateTime.now().toIso8601String(),
  //     modified_timestamp: DateTime.now().toIso8601String(),
  //   );
  //   await db.insert(
  //     'profiles',
  //     jerry.toMap(),
  //     conflictAlgorithm: ConflictAlgorithm.replace,
  //   );
  //   await db.insert(
  //     'profiles',
  //     barry.toMap(),
  //     conflictAlgorithm: ConflictAlgorithm.replace,
  //   );
  // }
}
