import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/screens/common_widgets/show_error_popup.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_entry_edit_repository.dart';

class HabitEntryEdit extends StatefulWidget {
  const HabitEntryEdit(this.habit, this.date, {super.key});

  final Habit habit;
  final String date;

  @override
  State<HabitEntryEdit> createState() => _HabitEntryEditState();
}

class _HabitEntryEditState extends State<HabitEntryEdit> {
  final HabitEntryEditRepository _repository = HabitEntryEditRepository();
  bool _hasEntryToday = false;
  late Habit habit;
  late String date;
  bool _isLoading = true;
  late bool hasEntryToday;
  String saveText = 'Save Entry';

  /// UI-only state
  late bool _repeatYes = true;
  final TextEditingController _percentageController = TextEditingController();
  List<TextEditingController> _journalControllers = [];

  TimeOfDay? _selectedTime;

  /// Mock UI inputs
  late int percentageOutOf;
  late List<String> journalQuestions = [];

  void _onEntryDelete() async {
    await _repository.deleteHabitEntry(habit, date);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _initialiseVariables() async {
    habit = widget.habit;
    date = widget.date;
    hasEntryToday = await _repository.hasEntry(habit, date);

    if (habit.habit_type == 'percentage') {
      percentageOutOf = await _repository.getPercentageOutOf(habit);
    } else if (habit.habit_type == 'journal') {
      journalQuestions = await _repository.getJournalQuestions(habit);
      for (final _ in journalQuestions) {
        _journalControllers.add(TextEditingController());
      }
    }

    if (hasEntryToday) {
      saveText = 'Edit Entry';
      _hasEntryToday = true;

      switch (habit.habit_type) {
        case 'repeating action':
          _repeatYes = await _repository.getRepeatingActionHabitCompletion(
            habit,
            date,
          );
          break;

        case 'percentage':
          _percentageController.text = await _repository
              .getPercentageCompletion(habit, date);
          break;

        case 'journal':
          final responses = await _repository.getJournalResponses(habit, date);

          _journalControllers = [];

          for (int i = 0; i < journalQuestions.length; i++) {
            if (i < responses.length) {
              _journalControllers.add(responses[i]);
            } else {
              _journalControllers.add(TextEditingController());
            }
          }
          break;
      }

      _selectedTime = await _repository.getHabitTime(habit, date);
    }

    if (mounted) {
      setState(() {});
      _isLoading = false;
    }
  }

  void createHabitEntry() async {
    if (habit.habit_type == 'percentage') {
      final percentageValue = int.tryParse(_percentageController.text);
      if (percentageValue == null ||
          percentageValue < 0 ||
          percentageValue > percentageOutOf) {
        ShowErrorPopup.showError(context, 'Invalid inputs.');
        return;
      }
    }

    //if selectedTime = now, then makes it the current time
    final TimeOfDay time;
    time = _selectedTime ?? TimeOfDay.fromDateTime(DateTime.now());
    if (hasEntryToday) {
      await _repository.editHabitEntry(
        habit,
        date,
        time,
        _repeatYes,
        _percentageController,
        _journalControllers,
      );
    } else {
      await _repository.createHabitEntry(
        habit,
        date,
        time,
        _repeatYes,
        _percentageController,
        _journalControllers,
      );
    }
    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  void initState() {
    _initialiseVariables();
    super.initState();
  }

  @override
  void dispose() {
    _percentageController.dispose();
    for (final c in _journalControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _timePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Time completed',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      _selectedTime = picked;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedTime == null
                            ? 'Now'
                            : _selectedTime!.format(context),
                      ),
                      const Icon(Icons.access_time),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _selectedTime = null;
                  });
                },
                child: const Text('Now'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _repeatingActionUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Completed?', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('Yes'),
                selected: _repeatYes,
                onSelected: (_) {
                  setState(() {
                    _repeatYes = true;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ChoiceChip(
                label: const Text('No'),
                selected: !_repeatYes,
                onSelected: (_) {
                  setState(() {
                    _repeatYes = false;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _percentageUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Progress', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: _percentageController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: 'Enter value',
            helperText: 'Out of $percentageOutOf',
          ),
        ),
      ],
    );
  }

  Widget _journalUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Journal', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        for (int i = 0; i < journalQuestions.length; i++) ...[
          Text(
            journalQuestions[i],
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _journalControllers[i],
            maxLines: null,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _habitSpecificUI() {
    switch (widget.habit.habit_type) {
      case 'repeating action':
        return _repeatingActionUI();
      case 'percentage':
        return _percentageUI();
      case 'journal':
        return _journalUI();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.habit.name), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.date, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 24),
              _habitSpecificUI(),
              const SizedBox(height: 24),
              _timePicker(context),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    createHabitEntry();
                  },
                  child: Text(saveText),
                ),
              ),
              if (_hasEntryToday) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      _onEntryDelete();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Delete Entry'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
