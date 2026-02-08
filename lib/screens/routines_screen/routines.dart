import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/screens/routines_screen/routine_create.dart';
import 'package:habit_journal_tracker/screens/routines_screen/routine_manage.dart';
import 'package:habit_journal_tracker/screens/routines_screen/routine_session.dart';
import 'package:habit_journal_tracker/screens/common_widgets/bottom_navigation_bar.dart';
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
  List<String> _routineLengths = [];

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
                        ? Text(_routineLengths[index])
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
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: 1,
        profile: profile,
      ),
    );
  }
}
