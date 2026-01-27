import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habits.dart';

class Routines extends StatefulWidget {
  const Routines({required this.profile, super.key});

  final Profile profile;

  @override
  State<Routines> createState() => _RoutinesState();
}

class _RoutinesState extends State<Routines> {
  /// UI-driven routines state
  /// bool = completed or not
  final List<MapEntry<Routine, bool>> _routines = [];

  void _bottomBarNavigate(int index) {
    switch (index) {
      case 0: // pressing habit page
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => Habits(profile: widget.profile),
            fullscreenDialog: true,
          ),
        );
        return;

      case 1: // pressing routine page
        return;

      case 2: // pressing analytics page
        //TODO: analytics page
        return;

      case 3: // pressing settings page
        //TODO: settings page
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Routines'), centerTitle: true),
      body: _routines.isEmpty
          ? const Center(child: Text('No routines created.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 120),
              itemCount: _routines.length,
              itemBuilder: (context, index) {
                final routine = _routines[index].key;
                final completed = _routines[index].value;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text(
                      routine.name,
                      style: TextStyle(
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.tune),
                      onPressed: () {
                        // manage routine (UI only)
                      },
                    ),
                    onTap: () {
                      // mark routine completed / open routine (UI only)
                    },
                  ),
                );
              },
            ),

      /// Create Routine FAB
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        heroTag: 'routine_fab',
        onPressed: () {
          // create routine (UI only)
        },
        child: const Icon(Icons.add),
      ),

      /// Bottom navigation
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1, // Routines active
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
