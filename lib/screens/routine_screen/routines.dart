import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habits.dart';
import 'package:habit_journal_tracker/screens/routine_screen/routine_create.dart';
import 'package:habit_journal_tracker/screens/routine_screen/routine_manage.dart';
import 'package:habit_journal_tracker/screens/routine_screen/routine_session.dart';
import 'package:habit_journal_tracker/services/routines_screen/routines_repository.dart';

class Routines extends StatefulWidget {
  const Routines({required this.profile, super.key});

  final Profile profile;

  @override
  State<Routines> createState() => _RoutinesState();
}

class _RoutinesState extends State<Routines> {
  final RoutinesRepository _repository = RoutinesRepository();
  late Profile profile;
  List<MapEntry<Routine, bool>> _routines = [];
  List<int> _routineLengths = [];

  void _bottomBarNavigate(int index) {
    switch (index) {
      case 0: // pressing habit page
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => Habits(profile: profile),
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

  void _onRoutineOpen(Routine routine) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoutineSession(routine: routine),
        fullscreenDialog: true,
      ),
    );
    _initialiseVariables();
    setState(() {});
  }

  void _onRoutineManage(Routine routine) async {
    if (mounted) {
      final managed = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RoutineManage(routine: routine),
          fullscreenDialog: true,
        ),
      );
      if (managed == true) {
        _initialiseVariables();
        setState(() {});
      }
    }
  }

  void _onRoutineCreate() async {
    if (mounted) {
      final created = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RoutineCreate(profile: profile),
          fullscreenDialog: true,
        ),
      );
      if (created == true) {
        _initialiseVariables();
        setState(() {});
      }
    }
  }

  Future<void> _initialiseVariables() async {
    final routineData = await _repository.loadRoutineData(profile);
    final routineLengths = await _repository.getRoutineLengths(routineData);
    setState(() {
      _routines = routineData;
      _routineLengths = routineLengths;
    });
  }

  @override
  void initState() {
    super.initState();
    profile = widget.profile;
    _initialiseVariables();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Routines'), centerTitle: true),
      body: _routines.isEmpty
          ? const Center(child: Text('No routines.'))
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
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: index < _routineLengths.length
                        ? Text('${_routineLengths[index].toString()} min')
                        : const Text('. . .'),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.tune),
                          onPressed: () {
                            _onRoutineManage(_routines[index].key);
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      _onRoutineOpen(routine);
                      //TODO: entering routine
                    },
                  ),
                );
              },
            ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        heroTag: 'routine_fab',
        onPressed: () {
          _onRoutineCreate();
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1,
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
