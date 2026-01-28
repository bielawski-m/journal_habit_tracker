import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/services/common_widgets/are_you_sure_dialog.dart';
import 'package:habit_journal_tracker/services/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/routines_screen/routine_manage_repository.dart';

class RoutineManage extends StatefulWidget {
  const RoutineManage({required this.routine, super.key});

  final Routine routine;

  @override
  State<RoutineManage> createState() => _RoutineManageState();
}

class _RoutineManageState extends State<RoutineManage> {
  final TextEditingController _routineNameController = TextEditingController(
    text: '. . .',
  );
  late Routine routine = widget.routine;
  final RoutineManageRepository _repository = RoutineManageRepository();

  // UI-only mock data
  List<Habit> _availableHabits = [];
  List<Habit> _routineHabits = [];

  @override
  void dispose() {
    _routineNameController.dispose();
    super.dispose();
  }

  void _onRoutineUpdate() async {
    if (_routineNameController.text.isEmpty) {
      ShowErrorPopup.showError(context, 'Routine name cannot be empty.');
      return;
    }
    if (_routineHabits.isEmpty) {
      ShowErrorPopup.showError(context, 'Routine requires at least one habit.');
      return;
    }

    String name = _routineNameController.text;
    await _repository.updateRoutine(
      routine,
      name,
      _routineHabits,
      _availableHabits,
    );
    if (mounted) Navigator.pop(context, true);
  }

  void _onRoutineDelete() async {
    var deleted = await showDialog(
      context: context,
      builder: (_) =>
          const AreYouSure('This will permanently delete the routine.'),
    );
    if (deleted == true) {
      await _repository.deleteRoutine(routine);
      if (mounted) Navigator.pop(context, true);
    }
  }

  void initialiseVariables() async {
    String routineName = await _repository.getRoutineName(routine);
    List<Habit> routineHabits = await _repository.loadRoutineHabits(routine);
    List<Habit> availableHabits = await _repository.loadAvailableHabits(
      routine,
    );
    setState(() {
      _routineNameController.text = routineName;
      _routineHabits = routineHabits;
      _availableHabits = availableHabits;
    });
  }

  @override
  void initState() {
    super.initState();
    initialiseVariables();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Routine'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              _onRoutineDelete();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Routine name
                  const Text(
                    'Routine Name',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _routineNameController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Routine name',
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Habits in routine
                  const Text(
                    'Habits in Routine',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),

                  if (_routineHabits.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      alignment: Alignment.center,
                      child: const Text(
                        'No habits in this routine',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),

                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _routineHabits.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final habit = _routineHabits.removeAt(oldIndex);
                        _routineHabits.insert(newIndex, habit);
                      });
                    },
                    itemBuilder: (context, index) {
                      final habit = _routineHabits[index];
                      return Card(
                        key: ValueKey(habit),
                        child: ListTile(
                          leading: const Icon(Icons.drag_handle),
                          title: Text(habit.name),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _routineHabits.remove(habit);
                                _availableHabits.add(habit);
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Available habits
                  const Text(
                    'Available Habits',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _availableHabits.length,
                    itemBuilder: (context, index) {
                      final habit = _availableHabits[index];
                      return Card(
                        child: ListTile(
                          title: Text(habit.name),
                          trailing: IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              setState(() {
                                _availableHabits.remove(habit);
                                _routineHabits.add(habit);
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Save button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _onRoutineUpdate();
                  },
                  child: const Text('Save Changes'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
