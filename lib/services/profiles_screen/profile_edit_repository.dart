import 'package:flutter/cupertino.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/database_service.dart';
import 'package:habit_journal_tracker/services/notification_service.dart';
import 'package:habit_journal_tracker/services/profiles_screen/pbkdf2_hash.dart';
import 'package:habit_journal_tracker/services/profiles_screen/profile_create_repository.dart';

class ProfileEditRepository {
  Future<void> updateProfile(
    Profile profile,
    String name,
    bool isPrivate,
    String? password,
    bool? useFaceId,
  ) async {
    int is_private = isPrivate ? 1 : 0;

    String Iso8601Time = DateTime.now().toIso8601String();

    try {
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
        await ProfileCreateRepository().createProfileAuthentication(
          uuidString,
          password,
          useFaceId,
          db,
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
    } catch (e, st) {
      debugPrint("error: $e");
      debugPrint("error: $st");
      rethrow;
    }
  }

  Future<void> deleteProfile(Profile profile) async {
    final db = await DatabaseService().database;
    final notificationService = NotificationService();
    await notificationService.initNotification();

    final notificationIdsMapQuery = await db.rawQuery(
      '''SELECT notification_days.notification_service_id as notif_id
        FROM habits, notifications, notification_days
        WHERE habits.profile_id = ?
        AND habits.habit_id = notifications.habit_id
        AND notification_days.notification_id = notifications.notification_id
      ''',
      [profile.profile_id],
    );
    for (final notifIdMapQuery in notificationIdsMapQuery) {
      final notificationId =
          int.tryParse(notifIdMapQuery['notif_id']?.toString() ?? '');
      if (notificationId == null) {
        continue;
      }
      await notificationService.deleteNotificationId(id: notificationId);
    }

    await db.transaction((txn) async {
      await txn.delete(
        'profiles',
        where: 'profile_id = ?',
        whereArgs: [profile.profile_id],
      );
      await txn.delete(
        'profile_authentications',
        where: 'profile_id = ?',
        whereArgs: [profile.profile_id],
      );
    });
  }
}
