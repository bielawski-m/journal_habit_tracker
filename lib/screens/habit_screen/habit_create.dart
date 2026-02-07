import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_create_repository.dart';
import 'package:sqflite/sqlite_api.dart';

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

  int _habitLengthIndex = 0;
  final List<int> _habitLengthIntervals = [
    10, 30, // seconds
    1, 2, 3, 5, 8, 10, 15, 20, 30, 60, // minutes
  ];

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

  void _onHabitCreated() async {
    String name = _nameController.text;
    if (name.isEmpty) {
      ShowErrorPopup.showError(context, 'Name cannot be empty');
      return;
    }

    String habit_type = _habitType;

    int habit_length = _habitLengthIntervals[_habitLengthIndex];
    if (_habitLengthIndex > 2) habit_length *= 60;

    int completions_goal = _completionsGoal;
    String notifications_type = _notificationType;
    int percentage_out_of = 0;
    List<String> questions = [];
    int selected_time_in_min = 0;
    List<String> selected_days = [];
    if (habit_type == 'percentage') {
      if (int.tryParse(_percentageController.text) == null ||
          _percentageController.text == '0') {
        ShowErrorPopup.showError(context, 'Percentage selected is not valid.');
        return;
      }
      percentage_out_of = int.parse(_percentageController.text);
    }
    if (habit_type == 'journal') {
      if (_journalQuestions.isEmpty) {
        ShowErrorPopup.showError(
          context,
          'Journal questions selected are not valid',
        );
        return;
      }

      questions = _journalQuestions;
    }
    if (notifications_type == 'manual') {
      if (_selectedDays.isEmpty) {
        ShowErrorPopup.showError(
          context,
          'Cannot set notifications with no days',
        );
        return;
      }
      int hours = _selectedTime.hour;
      int minutes = _selectedTime.minute;
      selected_time_in_min = (hours * 60) + minutes;
      selected_days = _selectedDays.toList();
    } //TODO: change it so that something else is called which then calls the original function so that txn is able to be enforced everywhere
    _repository.createHabit(
      profile,
      name,
      habit_type,
      habit_length,
      completions_goal,
      notifications_type,
      percentage_out_of,
      questions,
      selected_time_in_min,
      selected_days,
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _addJournalQuestion() async {
    // checks if text isn't empty, isn't already in list
    if (_journalQuestionController.text.isNotEmpty &&
        !_journalQuestions.contains(_journalQuestionController.text)) {
      setState(() {
        _journalQuestions.add(_journalQuestionController.text);
        _journalQuestionController.clear();
      });
    } else {
      ShowErrorPopup.showError(context, 'Invalid Journal Question Input.');
      return;
    }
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
                      _addJournalQuestion();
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

            // default selection
            Slider(
              value: _habitLengthIndex.toDouble(),
              min: 0,
              max: 11,
              divisions: 11,
              label: _habitLengthIndex < 2
                  ? '${_habitLengthIntervals[_habitLengthIndex]} sec'
                  : '${_habitLengthIntervals[_habitLengthIndex]} min',
              onChanged: (value) {
                setState(() {
                  _habitLengthIndex = value.round();
                });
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
