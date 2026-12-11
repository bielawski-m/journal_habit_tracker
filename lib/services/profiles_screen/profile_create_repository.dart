import 'package:flutter/foundation.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/profile_authentication.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'package:habit_journal_tracker/services/profiles_screen/pbkdf2_hash.dart';
import 'dart:convert';

const profileExportFormat = 'habit_journal_tracker_export';
const profileExportVersion = 1;

class ProfileImportException implements Exception {
  const ProfileImportException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProfileCreateRepository {
  Future<void> createProfile(
    String name,
    bool isPrivate,
    String? password,
    bool? useFaceId,
  ) async {
    final db = await DatabaseService().database;
    int is_private;
    is_private = isPrivate ? 1 : 0;

    String Iso8601Time = DateTime.now().toIso8601String();

    var uuid = Uuid();
    String uuidString = uuid.v4();

    try {
      await db.transaction((txn) async {
        await _createProfile(uuidString, name, is_private, Iso8601Time, txn);
        if (is_private == 0) {
          return;
        }
        await createProfileAuthentication(uuidString, password, useFaceId, txn);
      });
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
    String Iso8601Time,
    Transaction txn,
  ) async {
    var newProfile = Profile(
      profile_id: uuidString,
      name: name,
      is_private: is_private,
      created_timestamp: Iso8601Time,
      modified_timestamp: Iso8601Time,
    );

    await txn.insert(
      'profiles',
      newProfile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> createProfileAuthentication(
    String uuidString,
    String? password,
    bool? useFaceId,
    Transaction txn,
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

    await txn.insert(
      'profile_authentications',
      newProfileAuthentication.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> importProfile(String text) async {
    final dynamic decoded_raw;
    try {
      decoded_raw = jsonDecode(text);
    } catch (_) {
      throw const ProfileImportException('invalid json');
    }
    if (decoded_raw is not Map<String, dynamic>) {
      throw const ProfileImportException('invalid profile json');
    }
    final decoded = decoded_raw;

    final format = decoded['format'];
    if (format != null && format != profileExportFormat) {
      throw const ProfileImportException('unknown export format');
    }
    final version = decoded['version'];
    if (version != null && version != profileExportVersion) {
      throw const ProfileImportException('unsupported export version');
    }

    const table_order = <String>[
      'profiles',
      'profile_authentications',
      'habits',
      'habit_details',
      'journal_habit_questions',
      'entries',
      'journal_question_entries',
      'percentage_habit_details',
      'percentage_habit_entries',
      'repeating_action_entries',
      'notifications',
      'notification_days',
      'routines',
      'routine_tasks',
    ];

    List<Map<String, dynamic>> rowsFor(String table) {
      final value = decoded[table];
      if (value == null) {
        return const [];
      }
      if (value is not List) {
        throw ProfileImportException('invalid $table');
      }
      return value.map((row) {
        if (row is not Map) {
          throw ProfileImportException('invalid row in $table');
        }
        return row.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );
      }).toList();
    }

    String requireId(Map<String, dynamic> row, String table, String column) {
      final value = row[column];
      if (value is! String || value.isEmpty) {
        throw ProfileImportException('missing $column in $table');
      }
      return value;
    }

    final rows_by_table = <String, List<Map<String, dynamic>>>{
      for (final table in table_order) table: rowsFor(table),
    };

    final profiles = rows_by_table['profiles']!;
    if (profiles.isEmpty) {
      throw const ProfileImportException('no profile in JSON');
    }

    final profile_ids = profiles
        .map((row) => requireId(row, 'profiles', 'profile_id'))
        .toSet();
    final habit_ids = rows_by_table['habits']!
        .map((row) => requireId(row, 'habits', 'habit_id'))
        .toSet();
    final entry_ids = rows_by_table['entries']!
        .map((row) => requireId(row, 'entries', 'entry_id'))
        .toSet();
    final question_ids = rows_by_table['journal_habit_questions']!
        .map(
          (row) =>
              requireId(row, 'journal_habit_questions', 'question_id'),
        )
        .toSet();
    final notification_ids = rows_by_table['notifications']!
        .map((row) => requireId(row, 'notifications', 'notification_id'))
        .toSet();
    final routine_ids = rows_by_table['routines']!
        .map((row) => requireId(row, 'routines', 'routine_id'))
        .toSet();

    final references = <(String, String, Set<String>)>[
      ('habits', 'profile_id', profile_ids),
      ('profile_authentications', 'profile_id', profile_ids),
      ('routines', 'profile_id', profile_ids),
      ('habit_details', 'habit_id', habit_ids),
      ('journal_habit_questions', 'habit_id', habit_ids),
      ('entries', 'habit_id', habit_ids),
      ('journal_question_entries', 'entry_id', entry_ids),
      ('journal_question_entries', 'question_id', question_ids),
      ('percentage_habit_details', 'habit_id', habit_ids),
      ('percentage_habit_entries', 'entry_id', entry_ids),
      ('repeating_action_entries', 'entry_id', entry_ids),
      ('notifications', 'habit_id', habit_ids),
      ('notification_days', 'notification_id', notification_ids),
      ('routine_tasks', 'routine_id', routine_ids),
      ('routine_tasks', 'habit_id', habit_ids),
    ];
    for (final (table, column, valid_ids) in references) {
      for (final row in rows_by_table[table]!) {
        final value = requireId(row, table, column);
        if (!valid_ids.contains(value)) {
          throw ProfileImportException('unknown $column in $table');
        }
      }
    }

    final db = await DatabaseService().database;
    try {
      await db.transaction((txn) async {
        for (final profile_id in profile_ids) {
          final existing = await txn.query(
            'profiles',
            columns: ['profile_id'],
            where: 'profile_id = ?',
            whereArgs: [profile_id],
          );
          if (existing.isNotEmpty) {
            throw const ProfileImportException('profile already exists');
          }
        }

        for (final row in rows_by_table['notification_days']!) {
          row['notification_service_id'] =
              await DatabaseService().allocateNotificationId(txn);
        }

        final batch = txn.batch();
        for (final table in table_order) {
          for (final row in rows_by_table[table]!) {
            batch.insert(table, row);
          }
        }
        await batch.commit(noResult: true);
      });
      try {
        await NotificationService().scheduleProfileNotifications(profile_ids);
      } catch (e) {
        debugPrint('error: $e');
      }
    } on ProfileImportException {
      rethrow;
    } on DatabaseException {
      throw const ProfileImportException('import failed');
    }
  }

}
