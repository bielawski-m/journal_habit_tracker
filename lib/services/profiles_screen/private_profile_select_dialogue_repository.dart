import 'package:habit_journal_tracker/models/profile.dart';
import 'package:local_auth/local_auth.dart';
import 'package:habit_journal_tracker/services/profiles_screen/pbkdf2_hash.dart';
import 'package:habit_journal_tracker/services/database_service.dart';

class PrivateProfileSelectDialogueRepository {
  Future<bool> userFaceIDAuthenticate() async {
    final LocalAuthentication auth = LocalAuthentication();
    final bool isAuthenticated = await auth.authenticate(
      localizedReason: 'Please authenticate to log in.',
      biometricOnly: true,
    );
    return isAuthenticated;
  }

  Future<bool> userPasswordAuthenticated(
    Profile profile,
    String password,
  ) async {
    final db = await DatabaseService().database;
    final profile_id = profile.profile_id;

    final List<Map<String, dynamic>> queryResult = await db.rawQuery(
      '''SELECT profile_authentications.password_hash, profile_authentications.password_salt
    FROM profile_authentications
    WHERE profile_authentications.profile_id = ?
''',
      [profile_id],
    );

    final result = queryResult.firstOrNull;
    if (result == null) {
      return false;
    }
    final String passwordHash = result['password_hash'];
    final String salt = result['password_salt'];
    final pbkdf2 = PBKDF2_Hash();

    final passwordAttemptHash = pbkdf2.pbkdf2Hash(password, salt);
    if (passwordHash == passwordAttemptHash) {
      return true;
    } else {
      return false;
    }
  }
}
