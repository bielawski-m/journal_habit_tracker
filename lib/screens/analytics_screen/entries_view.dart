import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/screens/habits_screen/habit_entry_edit.dart';
import 'package:habit_journal_tracker/services/analytics_screen/entries_view_repository.dart';

class EntriesView extends StatefulWidget {
  const EntriesView({required this.entriesList, super.key});

  final List<Entry> entriesList;

  @override
  State<EntriesView> createState() => _EntriesViewState();
}

class _EntriesViewState extends State<EntriesView> {
  final EntriesViewRepository _repository = EntriesViewRepository();
  late List<Entry> entriesList = widget.entriesList;

  Map<String, List<Habit>> _entries = {};

  void _onHabitPressed(Habit habit, String date) async {
    final created = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HabitEntryEdit(habit, date),
        fullscreenDialog: true,
      ),
    );
    if (created == true) {
      initialiseVariables();
      setState(() {});
    }
  }

  void _onSortOptionsPressed(String selection) async {
    Map<String, List<Habit>> sortedEntries = _repository.mergeSort(
      _entries,
      selection,
    );
    setState(() {
      _entries = sortedEntries;
    });
  }

  void initialiseVariables() async {
    Map<String, List<Habit>> entries = await _repository.getEntriesMap(
      entriesList,
    );

    setState(() {
      _entries = entries;
    });
  }

  @override
  void initState() {
    super.initState();
    initialiseVariables();
  }

  void _showSortOptions() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Sort Entries'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Most Recent'),
                onTap: () {
                  Navigator.of(context).pop();
                  _onSortOptionsPressed('Recent');
                },
              ),
              ListTile(
                title: const Text('Oldest First'),
                onTap: () {
                  Navigator.of(context).pop();
                  _onSortOptionsPressed('Oldest');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entries'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () {
              _showSortOptions();
            },
          ),
        ],
      ),

      body: SafeArea(
        child: _entries.isEmpty
            ? const Center(
                child: Text(
                  'No entries available',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _entries.length,
                itemBuilder: (context, index) {
                  final date = _entries.keys.elementAt(index);
                  final habits = _entries[date]!;

                  return _buildEntryCard(date, habits);
                },
              ),
      ),
    );
  }

  Widget _buildEntryCard(String date, List<Habit> habits) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        title: Text(
          date,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        children: habits.map((habit) {
          return InkWell(
            onTap: () {
              _onHabitPressed(habit, date);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      habit.name,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
