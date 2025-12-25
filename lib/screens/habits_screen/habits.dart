//TODO: first do habit create, then habit view, -> also implement routines showing up
// -> as a different colour and being expandable and stuff -> will require changing the
/*functionality needed:
    * button to create a habit
    * -> new screen
    * be able to see all habits
    * -> be able to check off habits
    * --> habit crossed out (potential list of (habit, bool)
    * -> pressing results in pop-up, change data about entry
    * --> change at what time it was completed (include 'past midnight' option)
    * --> (rep act) whether they said y/n
    * --> (per) % they put
    * --> (jou) text entered for each response
    * --> add images to each entry
    * be able to create routines
    * -> new screen
    * habits should have a 'manage' button
    * -> new screen
    * the user should have the ability to see habits for days that've already happened
    * -> the user should be able to change the data for these days as they would for the current one
    * the user should be able to navigate to other screens through a bottom navigation bar
    * -> 'habits', 'analytics', 'settings'
    */

import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/habits_screen/habit_create.dart';
import 'package:habit_journal_tracker/services/habits_screen/habits_repository.dart';

/// Dummy Habit model for UI representation only
class Habit {
  final String name;
  Habit(this.name);
}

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

  //TODO: replace with real habit list
  /// UI-only mock data: List\<Habit, bool>
  final List<MapEntry<Habit, bool>> _habits = [
    MapEntry(Habit('Drink water'), false),
    MapEntry(Habit('Morning walk'), true),
    MapEntry(Habit('Read 10 pages'), false),
  ];

  DateTime _selectedDate = DateTime.now();

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _onPageChanged(int index) {
    // TODO: change this to include correct habits for different days
    setState(() {
      final difference = index - _initialPage;
      _selectedDate = DateTime.now().add(Duration(days: difference));
    });
  }

  void _onHabitCompleted(Habit habit) {
    //TODO: call a function from repo to do all sql stuff for an entry
  }

  void _onHabitManaged(Habit habit) {
    //TODO: manage habits button - popup, add extra UI for this
  }

  void _onRoutineCreate() {
    //TODO: create routine screen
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
        // _habitsFuture = _loadHabits();
        //TODO: make list work off of a FutureBuilder
        setState(() {});
      }
    }
  }

  void _onMainScreenChange(int index) {
    //TODO: tapping different screens (0 = habits, 1 = analytics, 2 = settings)
  }

  @override
  void initState() {
    profile = widget.profile;
    super.initState();
    //TODO: call a function from repo to fetch correct habits
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_formatDate(_selectedDate)),
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          _onPageChanged(index);
        },

        //TODO: change this to function with real habit object
        itemBuilder: (context, pageIndex) {
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: _habits.length,
            itemBuilder: (context, index) {
              final habitEntry = _habits[index];
              final habit = habitEntry.key;
              final completed = habitEntry.value;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Checkbox(
                    value: completed,
                    onChanged: (value) {
                      setState(() {
                        _habits[index] = MapEntry(habit, value ?? false);
                      });
                      _onHabitCompleted(habit);
                    },
                  ),
                  title: Text(
                    habit.name,
                    style: TextStyle(
                      decoration: completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () {
                      _onHabitManaged(habit);
                    },
                  ),
                ),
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
              heroTag: 'routine_fab',
              onPressed: () {
                _onRoutineCreate();
              },
              child: const Icon(Icons.repeat),
            ),
            FloatingActionButton(
              heroTag: 'habit_fab',
              onPressed: () {
                _onHabitCreate();
              },
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Habits',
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
          _onMainScreenChange(index);
        },
      ),
    );
  }
}
