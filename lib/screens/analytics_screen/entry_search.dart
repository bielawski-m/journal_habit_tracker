import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/entry.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/screens/analytics_screen/entries_view.dart';
import 'package:habit_journal_tracker/services/analytics_screen/entry_search_repository.dart';

class EntrySearch extends StatefulWidget {
  const EntrySearch({required this.profile, super.key});

  final Profile profile;

  @override
  State<EntrySearch> createState() => EntrySearchState();
}

class EntrySearchState extends State<EntrySearch> {
  late Profile profile = widget.profile;
  final EntrySearchRepository _repository = EntrySearchRepository();
  List<Habit> _allHabits = [];
  final Set<Habit> _selectedHabits = {};

  // UI: Map habit -> condition data
  Map<Habit, Map<String, dynamic>> _habitConditions = {};

  void _onEntrySearch() async {
    Map<Habit, Map<String, dynamic>> selectedHabitConditions = await _repository
        .getSelectedHabitConditions(_selectedHabits, _habitConditions);

    if (mounted) {
      if (_repository.errorCheck(context, selectedHabitConditions) == true) {
        return;
      }
    }

    List<Entry> entriesList = await _repository.getEntriesList(
      profile,
      selectedHabitConditions,
    );

    //TODO: remove repeated entries in entriesList
    List<Entry> uniqueEntriesList = [];
    for (Entry entry in entriesList) {
      if (uniqueEntriesList.contains(entry) == false) {
        uniqueEntriesList.add(entry);
      }
    }

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EntriesView(entriesList: uniqueEntriesList),
        ),
      );
    }
  }

  void initialiseVariables() async {
    var allHabits = await _repository.getHabits(profile);
    Map<Habit, Map<String, dynamic>> habitConditions = {};

    for (var habit in allHabits) {
      habitConditions[habit] = {
        'entryType': 'all', // 'all' or 'completed_or_not' or other
        'completed': null, // true/false if completed_or_not
        'percentageGreater': null,
        'percentageLess': null,
        'percentageEqual': null,
        'journalWords': <String>[],
      };
    }

    setState(() {
      _allHabits = allHabits;
      _habitConditions = habitConditions;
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
        title: const Text('Search Through Entries'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Select Habits',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _allHabits.map((habit) {
                final selected = _selectedHabits.contains(habit);
                return FilterChip(
                  label: Text(habit.name),
                  selected: selected,
                  onSelected: (bool value) {
                    setState(() {
                      if (value) {
                        _selectedHabits.add(habit);
                      } else {
                        _selectedHabits.remove(habit);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // For each selected habit, show conditions
            ..._selectedHabits.map((habit) => _buildHabitConditions(habit)),

            const SizedBox(height: 32),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // UI-only: data is available in _habitConditions
                  _onEntrySearch();
                },
                child: const Text('Search'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitConditions(Habit habit) {
    final conditions = _habitConditions[habit]!;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              habit.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Entry type selection
            const Text(
              'Select Entries',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            if (habit.habit_type == 'repeating action') ...[
              DropdownButton<String>(
                value: conditions['entryType'],
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All Entries')),
                  DropdownMenuItem(
                    value: 'completed_or_not',
                    child: Text('Completed or Not'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    conditions['entryType'] = value!;
                    if (value != 'completed_or_not') {
                      conditions['completed'] = null;
                    }
                  });
                },
              ),
            ],
            // If completed or not
            if (conditions['entryType'] == 'completed_or_not') ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Completed?'),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('Yes'),
                    selected: conditions['completed'] == true,
                    onSelected: (_) {
                      setState(() => conditions['completed'] = true);
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('No'),
                    selected: conditions['completed'] == false,
                    onSelected: (_) {
                      setState(() => conditions['completed'] = false);
                    },
                  ),
                ],
              ),
            ],
            if (habit.habit_type == 'percentage') ...[
              DropdownButton<String>(
                value: conditions['entryType'],
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All Entries')),
                  DropdownMenuItem(
                    value: 'percentage_conditions',
                    child: Text('Percentage Conditions'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    conditions['entryType'] = value!;
                  });
                },
              ),
            ],
            if (habit.habit_type == 'journal') ...[
              DropdownButton<String>(
                value: conditions['entryType'],
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All Entries')),
                  DropdownMenuItem(
                    value: 'journal_search',
                    child: Text('Journal Entry Search'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    conditions['entryType'] = value!;
                  });
                },
              ),
            ],
            // Percentage habit options
            if (habit.habit_type == 'percentage' &&
                conditions['entryType'] == 'percentage_conditions') ...[
              const SizedBox(height: 12),
              const Text(
                'Percentage Conditions',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('>'),
                    selected: conditions['percentageGreater'] != null,
                    onSelected: (_) {
                      setState(() {
                        if (conditions['percentageGreater'] == null) {
                          conditions['percentageGreater'] = '';
                          conditions['percentageEqual'] = null;
                        } else {
                          conditions['percentageGreater'] = null;
                        }
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('<'),
                    selected: conditions['percentageLess'] != null,
                    onSelected: (_) {
                      setState(() {
                        if (conditions['percentageLess'] == null) {
                          conditions['percentageLess'] = '';
                          conditions['percentageEqual'] = null;
                        } else {
                          conditions['percentageLess'] = null;
                        }
                      });
                    },
                  ),
                  FilterChip(
                    label: const Text('='),
                    selected: conditions['percentageEqual'] != null,
                    onSelected: (_) {
                      setState(() {
                        if (conditions['percentageEqual'] == null) {
                          conditions['percentageEqual'] = '';
                          conditions['percentageGreater'] = null;
                          conditions['percentageLess'] = null;
                        } else {
                          conditions['percentageEqual'] = null;
                        }
                      });
                    },
                  ),
                ],
              ),
              if (conditions['percentageGreater'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextField(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Greater than %',
                    ),
                    onChanged: (v) => conditions['percentageGreater'] = v,
                  ),
                ),
              if (conditions['percentageLess'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextField(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Less than %',
                    ),
                    onChanged: (v) => conditions['percentageLess'] = v,
                  ),
                ),
              if (conditions['percentageEqual'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextField(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Equal to %',
                    ),
                    onChanged: (v) => conditions['percentageEqual'] = v,
                  ),
                ),
            ],

            // Journal habit options
            if (habit.habit_type == 'journal' &&
                conditions['entryType'] == 'journal_search') ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    "Only words in apostrophes will be used (e.g. 'word1' 'word2')\n"
                    "If blank, all entries will be searched.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Enter words",
                    ),
                    onChanged: (v) {
                      conditions['journalWords'] = v.split(' ');
                    },
                  ),
                ],
              ),

              const SizedBox(height: 4),
            ],
          ],
        ),
      ),
    );
  }
}
