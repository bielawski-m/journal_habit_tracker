import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/services/habits_screen/habit_entry_edit_repository.dart';

class HabitEntryEdit extends StatefulWidget {
  const HabitEntryEdit(this.habit, this.date, this.completed, {super.key});

  final Habit habit;
  final String date;
  final bool completed;

  @override
  State<HabitEntryEdit> createState() => _HabitEntryEditState();
}

class _HabitEntryEditState extends State<HabitEntryEdit> {
  final HabitEntryEditRepository _repository = HabitEntryEditRepository();
  late Habit habit = widget.habit;
  late String date = widget.date;
  late bool completed = widget.completed;

  /// UI-only state
  bool _repeatYes = true;
  final TextEditingController _percentageController = TextEditingController();
  final List<TextEditingController> _journalControllers = [];

  TimeOfDay? _selectedTime;

  /// Mock UI inputs
  late int percentageOutOf;
  late List<String> journalQuestions = [];

  Future<void> _initialiseVariables() async {
    switch (habit.habit_type) {
      case 'repeating action':
        break;
      case 'percentage':
        percentageOutOf = await _repository.getPercentage(habit);
        break;
      case 'journal':
        journalQuestions = await _repository.getJournalQuestions(habit);
        for (final _ in journalQuestions) {
          _journalControllers.add(TextEditingController());
        }
        break;
      default:
        throw ArgumentError('invalid type of habit');
    }
    //TODO: separate load where if theres no entry for the day on the day then nothing is added but if there is an entry then it loads in the appropriate shit into the text for the day

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _initialiseVariables();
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
                    //TODO: functionality for making an entry or editing an entry if theres already an entry -> loading a habit loads all the parts
                    Navigator.pop(context, true);
                  },
                  child: const Text('Save Entry'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
