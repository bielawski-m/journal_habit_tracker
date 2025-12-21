import 'package:habit_journal_tracker/models/profile.dart';
import 'package:local_auth/local_auth.dart';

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
    /*TODO: functional password login */
    // get profile_authentication salt/hash from profile via inner join
    // pbkdf2 hash _passwordController.text with salt
    // compare with profile_authentication password_hash
    // -> if the same, return true
    // -> if not the same, return false
    profile.profile_id;
    return false;
  }
}
