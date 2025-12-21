import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:local_auth/local_auth.dart';
import 'package:habit_journal_tracker/services/pbkdf2_hash.dart';

/// UI-only dialog for unlocking a private profile
/// No authentication or backend logic included
class PrivateProfileUnlockDialog extends StatelessWidget {
  PrivateProfileUnlockDialog({required this.profile, super.key});
  final TextEditingController _passwordController = TextEditingController();
  final Profile profile;

  Future<bool> userFaceIDAuthenticate() async {
    final LocalAuthentication auth = LocalAuthentication();
    final bool isAuthenticated = await auth.authenticate(
      localizedReason: 'Please authenticate to log in.',
      biometricOnly: true,
    );
    return isAuthenticated;
  }

  Future<bool> userPasswordAuthenticated() async {
    /*TODO: functional password login */
    // get profile_authentication salt/hash from profile via inner join
    // pbkdf2 hash _passwordController.text with salt
    // compare with profile_authentication password_hash
    // -> if the same, return true
    // -> if not the same, return false
    profile.profile_id;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    void _showError(String text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), backgroundColor: Colors.red),
      );
    }

    return AlertDialog(
      title: const Text('Unlock Profile'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This profile is private.\nEnter your password or use Face ID to continue.',
          ),
          const SizedBox(height: 16),
          const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              hintText: 'Enter password',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.face),
              label: const Text('Use Face ID'),
              onPressed: () async {
                if (await LocalAuthentication().isDeviceSupported() == false) {
                  _showError('Device does not support biometrics.');
                }
                bool isAuthenticated = await userFaceIDAuthenticate();
                if (context.mounted) {
                  Navigator.of(context).pop(isAuthenticated);
                }
              },
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (await userPasswordAuthenticated() == true && context.mounted) {
              Navigator.of(context).pop(true);
            }
          },
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}
