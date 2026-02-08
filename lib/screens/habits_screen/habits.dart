import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/habits_screen/habit_create.dart';
import 'package:habit_journal_tracker/screens/habits_screen/habit_entry_edit.dart';
import 'package:habit_journal_tracker/screens/habits_screen/habit_manage.dart';
import 'package:habit_journal_tracker/screens/common_widgets/bottom_navigation_bar.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/common_services/format_date.dart';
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

  Future<int> _getWeeklyCompletions(Habit habit) async {
    final int = await _repository.getWeeklyCompletions(habit, _selectedDate);
    return int;
  }

  Future<int> _getWeeklyGoal(Habit habit) async {
    final int = await _repository.getHabitGoal(habit);
    return int;
  }

  Future<List<MapEntry<Habit, bool>>> _loadHabits(String selectedDate) async {
    final habitList = await _repository.loadHabitData(profile, selectedDate);
    return habitList;
  }

  void _onPageChanged(int index) {
    final difference = index - _initialPage;
    if (_selectedDate.add(Duration(days: difference)).isAfter(DateTime.now())) {
      ShowErrorPopup.showError(
        context,
        'Cant view days that haven\'t occured.',
      );
      _pageController.jumpToPage(_initialPage);
      return;
    }
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: difference));
      _habitsFuture = _loadHabits(FormatDate().formatDate(_selectedDate));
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
        _habitsFuture = _loadHabits(FormatDate().formatDate(_selectedDate));
        setState(() {});
      }
    }
  }

  void _onHabitOpened(Habit habit) async {
    if (mounted) {
      final bool? entryUpdated = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              HabitEntryEdit(habit, FormatDate().formatDate(_selectedDate)),
        ),
      );
      if (entryUpdated == true) {
        _habitsFuture = _loadHabits(FormatDate().formatDate(_selectedDate));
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
          _habitsFuture = _loadHabits(FormatDate().formatDate(_selectedDate));
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    profile = widget.profile;
    _habitsFuture = _loadHabits(FormatDate().formatDate(_selectedDate));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(FormatDate().formatDate(_selectedDate)),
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
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            style: TextStyle(
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _buildCompletionSubtext(habit),
                        ],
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
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        heroTag: 'habit_fab',
        onPressed: () {
          _onHabitCreate();
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: 0,
        profile: profile,
      ),
    );
  }

  Widget _buildCompletionSubtext(Habit habit) {
    return FutureBuilder<List<int>>(
      future: Future.wait([
        _getWeeklyCompletions(habit),
        _getWeeklyGoal(habit),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Text(
            '-- / --',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          );
        }

        final completed = snapshot.data![0];
        final goal = snapshot.data![1];

        return Text(
          '$completed / $goal',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
  }
}
