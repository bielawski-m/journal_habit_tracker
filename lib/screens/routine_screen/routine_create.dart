import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';

class RoutineCreate extends StatefulWidget {
  const RoutineCreate({required this.profile, super.key});

  final Profile profile;

  @override
  State<RoutineCreate> createState() => _RoutineCreateState();
}

class _RoutineCreateState extends State<RoutineCreate> {
  late Profile profile = widget.profile;
  final TextEditingController _routineNameController = TextEditingController();

  // UI-only mock data
  final List<String> _availableHabits = [
    'Drink Water',
    'Read',
    'Meditate',
    'Workout',
    'Journal',
  ];

  final List<String> _routineHabits = [];

  @override
  void dispose() {
    _routineNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Routine'), centerTitle: true),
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
                      hintText: 'Enter routine name',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Selected habits section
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
                        'No habits added yet',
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
                          title: Text(habit),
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

                  // Available habits section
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
                          title: Text(habit),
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

            // Create routine button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Create Routine'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
