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
      // final profileRowsMap = await databaseService.getTableRowsMap('profiles');
      // final profileRowData = List.generate(
      //   profileRowCount ?? 0,
      //   (index) => Profile.fromMap(profileRowsMap[index]),
      // );
      final profileRowData = await databaseService.getTableRowsList(
        Profile,
        'profiles',
      );

      return {
        "profileRowCount": profileRowCount,
        "profileRowData": profileRowData,
      };
    } catch (e, st) {
      print("error: $e");
      print(st);
      rethrow;
    }
  }

  Future<void> addDummyProfileData() async {
    final db = await DatabaseService().database;
    var jerry = Profile(
      profile_id: '1',
      name: 'jerry8',
      day_begin: 0,
      is_private: 0,
      created_timestamp: DateTime.now().toIso8601String(),
      modified_timestamp: DateTime.now().toIso8601String(),
    );
    await db.insert(
      'profiles',
      jerry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    var rows = await db.rawQuery('''SELECT COUNT(*)
    FROM profiles
''');
    int? count = Sqflite.firstIntValue(rows);
    print("profile count: $count");
  }
}
