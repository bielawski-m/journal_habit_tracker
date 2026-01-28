import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/common_widgets/show_error_popup.dart';
import 'package:local_auth/local_auth.dart';
import 'package:habit_journal_tracker/services/profile_screen/private_profile_select_dialogue_repository.dart';

class PrivateProfileUnlockDialog extends StatelessWidget {
  PrivateProfileUnlockDialog({
    required this.profile,
    required this.faceIDValid,
    super.key,
  });
  final _repository = PrivateProfileSelectDialogueRepository();
  final TextEditingController _passwordController = TextEditingController();
  final Profile profile;
  final bool faceIDValid;

  Future<bool> userFaceIDAuthenticated() async {
    bool authenticated = await _repository.userFaceIDAuthenticate();
    return authenticated;
  }

  Future<bool> userPasswordAuthenticated() async {
    final password = _passwordController.text;
    bool authenticated = await _repository.userPasswordAuthenticated(
      profile,
      password,
    );
    return authenticated;
  }

  @override
  Widget build(BuildContext context) {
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
              onPressed: faceIDValid
                  ? () async {
                      if (await LocalAuthentication().isDeviceSupported() ==
                          false) {
                        if (context.mounted) {
                          ShowErrorPopup.showError(
                            context,
                            'Device does not support biometrics.',
                          );
                        }
                      }
                      bool isAuthenticated = await userFaceIDAuthenticated();
                      if (context.mounted) {
                        Navigator.of(context).pop(isAuthenticated);
                      }
                    }
                  : null,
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
            bool isAuthenticated = await userPasswordAuthenticated();
            if (!isAuthenticated) {
              if (context.mounted) {
                ShowErrorPopup.showError(context, 'Incorrect password.');
              }
              return;
            }
            if (context.mounted) {
              Navigator.of(context).pop(true);
            }
          },
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}
