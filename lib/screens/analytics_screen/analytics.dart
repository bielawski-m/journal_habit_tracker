// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/analytics_screen/entry_search.dart';
import 'package:habit_journal_tracker/screens/analytics_screen/habit_analytics.dart';
import 'package:habit_journal_tracker/services/common_widgets/bottom_navigation_bar.dart';

class Analytics extends StatelessWidget {
  const Analytics({required this.profile, super.key});

  final Profile profile;

  void _onSearchThroughEntriesOpened(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EntrySearch(profile: profile)),
    );
  }

  void _onHabitAnalyticsOpened(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HabitAnalytics(profile: profile)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _AnalyticsOption(
                title: 'Search Through Entries',
                subtitle: 'Browse and filter past habit entries',
                icon: Icons.search,
                onTap: () {
                  _onSearchThroughEntriesOpened(context);
                },
              ),
              const SizedBox(height: 16),
              _AnalyticsOption(
                title: 'Habit Analytics',
                subtitle: 'View trends and statistics for habits',
                icon: Icons.bar_chart,
                onTap: () {
                  _onHabitAnalyticsOpened(context);
                  // UI only
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: 2,
        profile: profile,
      ),
    );
  }
}

class _AnalyticsOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _AnalyticsOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
