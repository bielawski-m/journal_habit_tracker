import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/profile_screen/profiles.dart';
import 'package:habit_journal_tracker/services/common_widgets/are_you_sure_dialog.dart';
import 'package:habit_journal_tracker/services/common_widgets/bottom_navigation_bar.dart';
import 'package:habit_journal_tracker/services/settings_screen/settings_repository.dart';

class Settings extends StatelessWidget {
  Settings({required this.profile, super.key});

  final Profile profile;
  final SettingsRepository _repository = SettingsRepository();

  void _onProfileLogout(BuildContext context) async {
    final loggedOut = await showDialog(
      context: context,
      builder: (_) => const AreYouSure(''),
    );
    if (loggedOut == true) {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ProfileSelect()),
        );
      }
    }
  }

  void _onAutomaticNotifSync() async {
    await _repository.automaticNotificationSync(profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          children: [
            const SizedBox(height: 24),

            // Account section
            _SettingsSection(
              title: 'Account',
              children: [
                _SettingsTile(
                  icon: Icons.logout,
                  title: 'Log out of profile',
                  isDestructive: true,
                  onTap: () {
                    _onProfileLogout(context);
                  },
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Notifications section
            _SettingsSection(
              title: 'Notifications',
              children: [
                _SettingsTile(
                  icon: Icons.sync,
                  title: 'Sync automatic notifications',
                  onTap: () {
                    _onAutomaticNotifSync();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: 3,
        profile: profile,
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red : null;

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: isDestructive ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
