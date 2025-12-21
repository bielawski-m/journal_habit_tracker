import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/services/profile_create_repository.dart';

class ProfileCreate extends StatefulWidget {
  const ProfileCreate({super.key});

  @override
  State<ProfileCreate> createState() => _ProfileCreateState();
}

class _ProfileCreateState extends State<ProfileCreate> {
  final ProfileCreateRepository _repository = ProfileCreateRepository();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPrivate = false;
  bool _useFaceId = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void _showError(String text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), backgroundColor: Colors.red),
      );
    }

    void _OnProfileCreate() {
      String name = _nameController.text;
      bool isPrivate = _isPrivate;
      String? password = _passwordController.text;
      bool? useFaceId = _useFaceId;

      if (name.isEmpty) {
        _showError('Profile name cannot be empty.');
        return;
      }
      if (isPrivate && password.isEmpty) {
        _showError('Password cannot be empty.');
        return;
      }
      //TODO: add all required settings into ios/android folders for faceID to function
      //-> test by adding camera to android emulator
      if (isPrivate == false) {
        password = null;
        useFaceId = null;
      }
      _repository.createProfile(name, isPrivate, password, useFaceId);
      Navigator.pop(context, true);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('New Profile')),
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
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    _OnProfileCreate();
                  },
                  child: const Text('Create Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
