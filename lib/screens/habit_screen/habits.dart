/*functionality needed:
    X button to create a habit
    X -> new screen
    X be able to see all habits
    X -> be able to check off habits
    X --> habit crossed out (potential list of (habit, bool)
    X -> pressing results in pop-up, change data about entry
    X --> change at what time it was completed (include 'past midnight' option)
    X --> (rep act) whether they said y/n
    X --> (per) % they put
    X --> (jou) text entered for each response
    - --> add images to each entry
    X habits should have a 'manage' button
    X -> new screen
    X the user should have the ability to see habits for days that've already happened
    X -> the user should be able to change the data for these days as they would for the current one
    * the user should be able to navigate to other screens through a bottom navigation bar
    * -> 'habits', 'routines', 'analytics', 'settings'
    */

//TODO: remove routines button, add routines section at the bottom then make routines screen where u cna group together blabla use of stacks n whatnot who cares then finish that hten work on other sections

import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habit_create.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habit_entry_edit.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habit_manage.dart';
import 'package:habit_journal_tracker/services/habits_screen/habits_repository.dart';

class Habits extends StatefulWidget {
  const Habits({required this.profile, super.key});

  final Profile profile;

  @override
  State<Habits> createState() => _HabitsState();
}

class _HabitsState extends State<Habits> {
  final HabitsRepository _repository = HabitsRepository();
  late Profile profile;

  static const int _initialPage = 10000;
  final PageController _pageController = PageController(
    initialPage: _initialPage,
  );

  /// UI-driven habits state
  late List<MapEntry<Habit, bool>> _habits;

  late Future<List<MapEntry<Habit, bool>>> _habitsFuture;

  DateTime _selectedDate = DateTime.now();

  void _showError(String text) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text), backgroundColor: Colors.red));
  }

  Future<List<MapEntry<Habit, bool>>> _loadHabits(String selectedDate) async {
    final habitList = await _repository.loadHabitData(profile, selectedDate);
    return habitList;
  }

  void _onPageChanged(int index) {
    final difference = index - _initialPage;
    if (_selectedDate.add(Duration(days: difference)).isAfter(DateTime.now())) {
      _showError('Cant view days that haven\'t occured.');
      _pageController.jumpToPage(_initialPage);
      return;
    }
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: difference));
      _habitsFuture = _loadHabits(_repository.formatDate(_selectedDate));
    });
  }

  void _onHabitCreate() async {
    if (mounted) {
      final created = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => HabitCreate(profile: profile),
          fullscreenDialog: true,
        ),
      );
      if (created == true) {
        _habitsFuture = _loadHabits(_repository.formatDate(_selectedDate));
        setState(() {});
      }
    }
  }

  void _onHabitOpened(Habit habit) async {
    if (mounted) {
      final bool? entryUpdated = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              HabitEntryEdit(habit, _repository.formatDate(_selectedDate)),
        ),
      );
      if (entryUpdated == true) {
        _habitsFuture = _loadHabits(_repository.formatDate(_selectedDate));
        setState(() {});
      }
    }
  }

  void _onHabitManaged(Habit habit) async {
    if (mounted) {
      final bool? entryUpdated = await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => HabitManage(habit)));
      if (entryUpdated == true) {
        setState(() {
          _habitsFuture = _loadHabits(_repository.formatDate(_selectedDate));
        });
      }
    }
  }

  void _bottomBarNavigate(int index) {
    switch (index) {
      case 0: // pressing habit page
        return;

      case 1: // perssing routine page
        Navigator.pop();
        return;

      case 2: // perssing routine page
        return;

      case 3: // perssing settings page
        return;
    }
  }

  @override
  void initState() {
    super.initState();
    profile = widget.profile;
    _habitsFuture = _loadHabits(_repository.formatDate(_selectedDate));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_repository.formatDate(_selectedDate)),
        centerTitle: true,
      ),
      body: FutureBuilder<List<MapEntry<Habit, bool>>>(
        future: _habitsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading habits'));
          }

          _habits = snapshot.data ?? [];

          if (_habits.isEmpty) {
            return const Center(child: Text('No habits.'));
          }

          return PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: null,
            itemBuilder: (context, _) {
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 120),
                itemCount: _habits.length,
                itemBuilder: (context, index) {
                  final habit = _habits[index].key;
                  final completed = _habits[index].value;

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Text(
                        habit.name,
                        style: TextStyle(
                          decoration: completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      onTap: () {
                        _onHabitOpened(habit);
                      },
                      trailing: IconButton(
                        icon: const Icon(Icons.tune),
                        onPressed: () {
                          // pressing habit manage
                          _onHabitManaged(habit);
                        },
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FloatingActionButton(
              heroTag: 'habit_fab',
              onPressed: _onHabitCreate,
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Habits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Routines',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        onTap: (index) {
          _bottomBarNavigate(index);
        },
      ),
    );
  }
}
