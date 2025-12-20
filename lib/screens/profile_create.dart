//TODO: implement profile_authentication buttons if profile is private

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
  bool _isPrivate = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    void _showError() {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile name cannot be empty."),
          backgroundColor: Colors.red,
        ),
      );
    }

    void _OnProfileCreate(String name, bool isPrivate) {
      if (name.isEmpty) {
        _showError();
        return;
      }
      _repository.createProfile(name, isPrivate);
      Navigator.pop(context, true);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('New Profile'), centerTitle: true),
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
                        });
                      },
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    String profileName = _nameController.text;
                    _OnProfileCreate(profileName, _isPrivate);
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
