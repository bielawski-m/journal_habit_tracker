import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_create_repository.dart';

class HabitCreate extends StatefulWidget {
  const HabitCreate({required this.profile, super.key});

  final Profile profile;

  @override
  State<HabitCreate> createState() => _HabitCreateState();
}

class _HabitCreateState extends State<HabitCreate> {
  final HabitCreateRepository _repository = HabitCreateRepository();
  late Profile profile;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _percentageController = TextEditingController();
  final TextEditingController _journalQuestionController =
      TextEditingController();

  String _habitType = 'repeating action';
  int _habitLength = 0;
  bool _isWidgetable = false;
  bool _isTimed = false;
  int _completionsGoal = 0;
  String _notificationType = 'off';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  final Set<String> _selectedDays = {};

  final List<String> _journalQuestions = [];

  @override
  void dispose() {
    _nameController.dispose();
    _percentageController.dispose();
    _journalQuestionController.dispose();
    super.dispose();
  }

  void _showError(String text) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text), backgroundColor: Colors.red));
  }

  void _onHabitCreated() {
    String name = _nameController.text;
    if (name.isEmpty) {
      _showError('Name cannot be empty');
      return;
    }

    String habit_type = _habitType;
    int habit_length = _habitLength;
    int is_widgetable = _isWidgetable ? 1 : 0;
    int is_timed = _isTimed ? 1 : 0;
    int completions_goal = _completionsGoal;
    String notifications_type = _notificationType;
    int percentage_out_of = 0;
    List<String> questions = [];
    int selected_time_in_min = 0;
    List<String> selected_days = [];
    if (habit_type == 'percentage') {
      if (int.tryParse(_percentageController.text) == null ||
          _percentageController.text == '0') {
        _showError('Percentage selected is not valid.');
        return;
      }
      percentage_out_of = int.parse(_percentageController.text);
    }
    if (habit_type == 'journal') {
      if (_journalQuestions.isEmpty) {
        _showError('Journal questions selected are not valid');
        return;
      }
      questions = _journalQuestions;
    }
    if (notifications_type == 'manual') {
      if (_selectedDays.isEmpty) {
        _showError('Cannot set notifications with no days');
        return;
      }
      int hours = _selectedTime.hour;
      int minutes = _selectedTime.minute;
      selected_time_in_min = (hours * 60) + minutes;
      selected_days = _selectedDays.toList();
    }
    _repository.createHabit(
      profile,
      name,
      habit_type,
      habit_length,
      is_widgetable,
      is_timed,
      completions_goal,
      notifications_type,
      percentage_out_of,
      questions,
      selected_time_in_min,
      selected_days,
    );
    Navigator.of(context).pop(true);
  }

  @override
  void initState() {
    profile = widget.profile;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Habit'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Habit Name',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter habit name',
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Habit Type',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _habitType,
              items: const [
                DropdownMenuItem(
                  value: 'repeating action',
                  child: Text('Repeating Action'),
                ),
                DropdownMenuItem(
                  value: 'percentage',
                  child: Text('Percentage'),
                ),
                DropdownMenuItem(value: 'journal', child: Text('Journal')),
              ],
              onChanged: (value) {
                setState(() {
                  _habitType = value!;
                });
              },
            ),

            if (_habitType == 'percentage') ...[
              const SizedBox(height: 24),
              const Text(
                'Percentage Out Of',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _percentageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter percentage value',
                ),
              ),
            ],

            if (_habitType == 'journal') ...[
              const SizedBox(height: 24),
              const Text(
                'Journal Questions',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _journalQuestions.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex--;
                    final item = _journalQuestions.removeAt(oldIndex);
                    _journalQuestions.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  return ListTile(
                    key: ValueKey(_journalQuestions[index]),
                    title: Text(_journalQuestions[index]),
                    leading: const Icon(Icons.drag_handle),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        setState(() {
                          _journalQuestions.removeAt(index);
                        });
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _journalQuestionController,
                      decoration: const InputDecoration(
                        hintText: 'New question',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      if (_journalQuestionController.text.isNotEmpty) {
                        setState(() {
                          _journalQuestions.add(
                            _journalQuestionController.text,
                          );
                          _journalQuestionController.clear();
                        });
                      }
                    },
                  ),
                ],
              ),
            ],

            const SizedBox(height: 24),
            const Text(
              'Habit Length (minutes)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: _habitLength.toDouble(),
              min: 0,
              max: 60,
              divisions: 12,
              label: '$_habitLength min',
              onChanged: (value) {
                setState(() {
                  _habitLength = (value / 5).round() * 5;
                });
              },
            ),

            SwitchListTile(
              title: const Text('Widgetable'),
              value: _isWidgetable,
              onChanged: (value) {
                setState(() => _isWidgetable = value);
              },
            ),
            SwitchListTile(
              title: const Text('Timed'),
              value: _isTimed,
              onChanged: (value) {
                setState(() => _isTimed = value);
              },
            ),

            const SizedBox(height: 24),
            const Text(
              'Weekly Completion Goal',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: _completionsGoal.toDouble(),
              min: 0,
              max: 7,
              divisions: 7,
              label: '$_completionsGoal / week',
              onChanged: (value) {
                setState(() => _completionsGoal = value.round());
              },
            ),

            const SizedBox(height: 24),
            const Text(
              'Notification Type',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _notificationType,
              items: const [
                DropdownMenuItem(value: 'off', child: Text('Off')),
                DropdownMenuItem(value: 'manual', child: Text('Manual')),
                DropdownMenuItem(value: 'automatic', child: Text('Automatic')),
              ],
              onChanged: (value) {
                setState(() {
                  _notificationType = value!;
                });
              },
            ),

            if (_notificationType == 'manual') ...[
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Time of Day'),
                trailing: Text(_selectedTime.format(context)),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: _selectedTime,
                  );
                  if (time != null) {
                    setState(() => _selectedTime = time);
                  }
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                    .map(
                      (day) => FilterChip(
                        label: Text(day),
                        selected: _selectedDays.contains(day),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedDays.add(day);
                            } else {
                              _selectedDays.remove(day);
                            }
                          });
                        },
                      ),
                    )
                    .toList(),
              ),
            ],

            const SizedBox(height: 32),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _onHabitCreated();
                },
                child: const Text('Create Habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
