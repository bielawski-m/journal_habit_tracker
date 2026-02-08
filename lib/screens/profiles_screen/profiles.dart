import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/habits_screen/habits.dart';
import 'package:habit_journal_tracker/screens/profiles_screen/profile_edit.dart';
import 'package:habit_journal_tracker/services/profiles_screen/profiles_repository.dart';
import 'package:habit_journal_tracker/screens/profiles_screen/profile_create.dart';
import 'package:habit_journal_tracker/screens/profiles_screen/private_profile_select_dialogue.dart';

class ProfileSelect extends StatefulWidget {
  const ProfileSelect({super.key});

  @override
  State<ProfileSelect> createState() => _ProfileSelectState();
}

class _ProfileSelectState extends State<ProfileSelect> {
  final ProfileSelectRepository _repository = ProfileSelectRepository();

  late Future<List<Profile>> _profilesFuture;

  Future<List<Profile>> _loadProfiles() async {
    final data = await _repository.loadProfileData();
    return data["profileRowData"] as List<Profile>;
  }

  void _onNewProfilePressed() async {
    if (mounted) {
      final created = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProfileCreate(),
          fullscreenDialog: true,
        ),
      );
      if (created == true) {
        _profilesFuture = _loadProfiles();
        setState(() {});
      }
    }
  }

  void _onProfileEdited(Profile profile) async {
    final bool faceIDValid;
    if (profile.is_private == 1) {
      faceIDValid = await _repository.faceIDValid(profile);
      if (mounted) {
        final unlocked = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => PrivateProfileUnlockDialog(
            profile: profile,
            faceIDValid: faceIDValid,
          ),
        );
        if (unlocked == false) {
          return;
        }
      }
    } else {
      faceIDValid = false;
    }
    if (mounted) {
      final edited = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              ProfileEdit(profile: profile, faceIDValid: faceIDValid),
          fullscreenDialog: true,
        ),
      );
      if (edited == true) {
        _profilesFuture = _loadProfiles();
        setState(() {});
      }
    }
  }

  void _onProfileOpened(Profile profile) async {
    //TODO: test faceID profile open on device where biometrics work
    if (profile.is_private == 1) {
      final faceIDValid = await _repository.faceIDValid(profile);
      if (mounted) {
        final unlocked = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => PrivateProfileUnlockDialog(
            profile: profile,
            faceIDValid: faceIDValid,
          ),
        );
        if (unlocked == false) {
          return;
        }
      }
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => Habits(profile: profile),
          fullscreenDialog: true,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _profilesFuture = _loadProfiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Profile'), centerTitle: true),
      body: FutureBuilder<List<Profile>>(
        future: _profilesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: \'${snapshot.error}\''));
          }

          final profiles = snapshot.data ?? [];

          if (profiles.isEmpty) {
            return const Center(child: Text('No profiles found.'));
          }

          return ListView.builder(
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final profile = profiles[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(profile.name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          _onProfileEdited(profile);
                        },
                        child: const Text('Edit'),
                      ),
                      Icon(
                        profile.is_private == 1 ? Icons.lock : Icons.lock_open,
                        size: 20,
                        color: profile.is_private == 1
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                      ),
                    ],
                  ),
                  onTap: () {
                    _onProfileOpened(profile);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: _onNewProfilePressed,
        child: const Icon(Icons.add),
      ),
    );
  }
}
