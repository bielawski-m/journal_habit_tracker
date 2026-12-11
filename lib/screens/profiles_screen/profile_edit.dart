import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/common_widgets/are_you_sure_dialog.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/profiles_screen/profile_edit_repository.dart';

class ProfileEdit extends StatefulWidget {
  const ProfileEdit({
    required this.profile,
    required this.faceIDValid,
    super.key,
  });

  final Profile profile;
  final bool faceIDValid;

  @override
  State<ProfileEdit> createState() => _ProfileEditState();
}

class _ProfileEditState extends State<ProfileEdit> {
  late Profile profile;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPrivate = false;
  bool _useFaceId = false;

  @override
  void initState() {
    _useFaceId = widget.faceIDValid;
    profile = widget.profile;
    super.initState();
    initialise();
  }

  Future<void> initialise() async {
    _nameController.text = profile.name;
    if (profile.is_private == 1) {
      _isPrivate = true;
    } else {
      _isPrivate = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void _OnProfileEdit() async {
      String name = _nameController.text;
      bool isPrivate = _isPrivate;
      String? password = _passwordController.text;
      bool? useFaceId = _useFaceId;

      if (name.isEmpty) {
        ShowErrorPopup.showError(context, 'Profile name cannot be empty.');
        return;
      }
      if (isPrivate && password.isEmpty) {
        ShowErrorPopup.showError(context, 'Password cannot be empty.');
        return;
      }
      if (isPrivate == false) {
        password = null;
        useFaceId = null;
      }

      final repository = ProfileEditRepository();
      try {
        await repository.updateProfile(
          profile,
          name,
          isPrivate,
          password,
          useFaceId,
        );
      } catch (_) {
        if (context.mounted) {
          ShowErrorPopup.showError(context, 'could not update profile');
        }
        return;
      }
      if (context.mounted) {
        Navigator.pop(context, true);
      }
    }

    void _OnProfileDelete() async {
      final repository = ProfileEditRepository();
      var deleted = await showDialog(
        context: context,
        builder: (_) => const AreYouSure(
          'This will permanently delete the profile and all data associated with it.',
        ),
      );
      if (deleted != true || !context.mounted) {
        return;
      }
      try {
        await repository.deleteProfile(profile);
      } catch (_) {
        if (context.mounted) {
          ShowErrorPopup.showError(
            context,
            'Could not delete profile. Please try again.',
          );
        }
        return;
      }
      if (context.mounted) {
        Navigator.pop(context, true);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile Name',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Enter profile name',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 24),
              const Text(
                'Private Profile',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_isPrivate ? 'Yes' : 'No'),
                    Switch(
                      value: _isPrivate,
                      onChanged: (value) {
                        setState(() {
                          _isPrivate = value;
                          if (!_isPrivate) {
                            _useFaceId = false;
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              if (_isPrivate) ...[
                const SizedBox(height: 24),
                const Text(
                  'Password',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: 'Enter password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Use Face ID',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_useFaceId ? 'Enabled' : 'Disabled'),
                      Switch(
                        value: _useFaceId,
                        onChanged: (value) {
                          setState(() {
                            _useFaceId = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  onPressed: () {
                    _OnProfileDelete();
                  },
                  child: const Text('Delete Profile'),
                ),
              ),

              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    _OnProfileEdit();
                  },
                  child: const Text('Update Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
