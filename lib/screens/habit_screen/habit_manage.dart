import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/screens/common_widgets/are_you_sure_dialog.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_manage_repository.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_entry_edit_repository.dart';

/// =====================
/// HABIT MANAGE SCREEN (UI ONLY)
/// =====================
class HabitManage extends StatefulWidget {
  const HabitManage(this.habit, {super.key});

  final Habit habit;

  @override
  State<HabitManage> createState() => _HabitManageState();
}

class _HabitManageState extends State<HabitManage> {
  final HabitManageRepository _repository = HabitManageRepository();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _percentageController = TextEditingController();
  final TextEditingController _journalQuestionController =
      TextEditingController();

  late Habit habit;
  String _habitType = 'repeating action';

  int _habitLengthIndex = 0;
  final List<int> _habitLengthIntervals = [
    10, 30, // seconds
    1, 2, 3, 5, 8, 10, 15, 20, 30, 60, // minutes
  ];

  int _completionsGoal = 0;
  String _notificationType = 'off';

  List<String> _journalQuestions = [];

  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  List<String> _selectedDays = [];

  Future<void> _deleteHabit() async {
    final deleted = await showDialog(
      context: context,
      builder: (_) => const AreYouSure(
        'This will permanently delete this habit and entries involving it.',
      ),
    );
    if (deleted == true) {
      await _repository.deleteHabit(habit);
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  Future<void> _initialiseVariables() async {
    habit = widget.habit;
    _nameController.text = habit.name;
    _habitType = habit.habit_type;
    _habitLengthIndex = await _repository.getHabitLengthIndex(habit);
    _completionsGoal = await _repository.getHabitCompletionsGoal(habit);
    _notificationType = await _repository.getNotificationType(habit);

    if (_notificationType == 'manual') {
      _selectedTime = await _repository.getSelectedTime(habit);
      _selectedDays = await _repository.getSelectedDays(habit);
    }

    switch (_habitType) {
      case 'repeating action':
        break;

      case 'percentage':
        // get percentage
        _percentageController.text =
            (await HabitEntryEditRepository().getPercentageOutOf(
              habit,
            )).toString();
        break;

      case 'journal':
        // get journal
        _journalQuestions = await HabitEntryEditRepository()
            .getJournalQuestions(habit);
        break;
    }
    setState(() {});
  }

  Future<void> _onHabitChangesSaved() async {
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
    int manual_notification_selected_time_in_min = 0;
    List<String> manual_notification_selected_days = [];

    if (habit_type == 'percentage') {
      if (int.tryParse(_percentageController.text) == null ||
          _percentageController.text == '0' ||
          int.tryParse(_percentageController.text) == null ||
          int.parse(_percentageController.text) < 0) {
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
      manual_notification_selected_time_in_min = (hours * 60) + minutes;
      manual_notification_selected_days = _selectedDays.toList();
    }

    if (await _repository.requiresWarning(
      habit,
      habit_type,
      percentage_out_of,
      questions,
    )) {
      if (mounted) {
        final confirmed = await showDialog(
          context: context,
          builder: (_) => const AreYouSure(
            'The changes made to this habit require that all previous entries for this habit are deleted in order to maintain data integrity.',
          ),
        );

        if (confirmed == false) {
          return;
        } else {
          await _repository.deleteEntries(habit);
        }
      }
    }

    await _repository.updateHabit(
      habit,
      name,
      habit_type,
      habit_length,
      completions_goal,
      notifications_type,
      percentage_out_of,
      questions,
      manual_notification_selected_time_in_min,
      manual_notification_selected_days,
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  void initState() {
    _initialiseVariables();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Habit'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await _deleteHabit();
            },
          ),
        ],
      ),
      body: ListView(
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
              hintText: 'Habit name',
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
              DropdownMenuItem(value: 'percentage', child: Text('Percentage')),
              DropdownMenuItem(value: 'journal', child: Text('Journal')),
            ],
            onChanged: (v) => setState(() => _habitType = v!),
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
                hintText: 'e.g. 100',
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
                  final q = _journalQuestions.removeAt(oldIndex);
                  _journalQuestions.insert(newIndex, q);
                });
              },
              itemBuilder: (context, index) => ListTile(
                key: ValueKey(_journalQuestions[index]),
                title: Text(_journalQuestions[index]),
                leading: const Icon(Icons.drag_handle),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      setState(() => _journalQuestions.removeAt(index)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _journalQuestionController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'New question',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    if (_journalQuestionController.text.isNotEmpty) {
                      setState(() {
                        _journalQuestions.add(_journalQuestionController.text);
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
            'Habit Length',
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
            onChanged: (v) => setState(() => _completionsGoal = v.round()),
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
            onChanged: (v) => setState(() => _notificationType = v!),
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
            child: ElevatedButton(
              onPressed: () {
                _onHabitChangesSaved();
              },
              child: const Text('Save Changes'),
            ),
          ),
        ],
      ),
    );
  }
}
