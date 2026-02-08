import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/analytics_screen/analytics.dart';
import 'package:habit_journal_tracker/screens/habits_screen/habits.dart';
import 'package:habit_journal_tracker/screens/routines_screen/routines.dart';
import 'package:habit_journal_tracker/screens/settings_screen/settings.dart';

class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Profile profile;

  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.profile,
  });

  void _bottomBarNavigate(BuildContext context, int index) {
    if (index == currentIndex) {
      return;
    }

    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Habits(profile: profile)),
        );
        return;

      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Routines(profile: profile)),
        );
        return;

      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Analytics(profile: profile)),
        );
        return;

      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Settings(profile: profile)),
        );
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: (index) => _bottomBarNavigate(context, index),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.check_circle),
          label: 'Habits',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Routines'),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Analytics',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
    );
  }
}
