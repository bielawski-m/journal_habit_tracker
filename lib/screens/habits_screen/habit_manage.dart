//TODO: make deleting habit work and check if it correctly recursively deletes all else
//TODO: make saving habit changes work
//-> TODO: make it warn user if it will cause damage to things like analytics

import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_manage_repository.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_entry_edit_repository.dart';

/// =====================
/// REUSABLE CONFIRMATION POPUP (UI ONLY)
/// =====================
class AreYouSure extends StatelessWidget {
  const AreYouSure(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Are you sure?',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      content: Text(message, style: const TextStyle(fontSize: 14)),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, true);
          },
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}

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
  int _habitLength = 0;
  int _completionsGoal = 0;
  String _notificationType = 'off';

  List<String> _journalQuestions = [];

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
    _habitLength = await _repository.getHabitLength(habit);
    _completionsGoal = await _repository.getHabitCompletionsGoal(habit);
    _notificationType = await _repository.getNotificationType(habit);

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
            'Habit Length (minutes)',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          Slider(
            value: _habitLength.toDouble(),
            min: 0,
            max: 60,
            divisions: 12,
            label: '$_habitLength min',
            onChanged: (v) =>
                setState(() => _habitLength = (v / 5).round() * 5),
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

          const SizedBox(height: 32),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('Save Changes'),
            ),
          ),
        ],
      ),
    );
  }
}
