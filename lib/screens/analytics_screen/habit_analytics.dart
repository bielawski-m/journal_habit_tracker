import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/profile.dart';
import 'package:habit_journal_tracker/services/analytics_screen/habit_analytics_repository.dart';

<<<<<<< HEAD
class HabitAnalytics extends StatefulWidget {
  const HabitAnalytics({required this.profile, super.key});

  final Profile profile;

  @override
  State<HabitAnalytics> createState() => _HabitAnalyticsState();
}

class _HabitAnalyticsState extends State<HabitAnalytics> {
  final HabitAnalyticsRepository _repository = HabitAnalyticsRepository();
  late Profile profile = widget.profile;
  // UI-only habit list (you will load this later)
  List<Habit> _allHabits = [];

  Habit? _primaryHabit;
  Habit? _secondaryHabit;

  /// -----------------------------
  /// UI-ONLY ANALYTICS VARIABLES
  /// (easy to setState later)
  /// -----------------------------

  int _primaryTotalCompletions = 0;
  double _primaryAverageValue = 0;
  String _primaryAverageTime = '--:--';

  int _secondaryTotalCompletions = 0;
  double _secondaryAverageValue = 0;
  String _secondaryAverageTime = '--:--';

  // Comparison text (shown only if two habits selected)
  String comparisonSummaryText =
      'Habit A is completed more consistently than Habit B.';

  void _initialiseHabitValues(Habit habit, String type) async {
    final int totalCompletions = await _repository.getTotalCompletions(habit);
    final double averageValue = await _repository.getAverageValue(habit);
    final String averageTime = await _repository.getAverageTime(habit);

    setState(() {
      if (type == 'primary') {
        _secondaryHabit = null;
        _primaryHabit = habit;
        _primaryTotalCompletions = totalCompletions;
        _primaryAverageValue = averageValue;
        _primaryAverageTime = averageTime;
      }
      if (type == 'secondary') {
        _secondaryHabit = habit;
        _secondaryTotalCompletions = totalCompletions;
        _secondaryAverageValue = averageValue;
        _secondaryAverageTime = averageTime;
        // TODO: comparison summary text after big calculations
      }
    });
  }

  void initialiseVariables() async {
    final _habits = await _repository.getHabits(profile);

    setState(() {
      _allHabits = _habits;
    });
  }

  @override
  void initState() {
    initialiseVariables();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habit Analytics'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            /// Primary habit selector
            const Text(
              'Select Habit',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<Habit>(
              initialValue: _primaryHabit,
              hint: const Text('Choose a habit'),
              items: _allHabits
                  .map(
                    (habit) =>
                        DropdownMenuItem(value: habit, child: Text(habit.name)),
                  )
                  .toList(),
              onChanged: (habit) {
                if (habit != null) _initialiseHabitValues(habit, 'primary');
              },
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),

            const SizedBox(height: 16),

            /// Secondary habit selector (optional)
            if (_primaryHabit != null)
              const Text(
                'Compare With (Optional)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: 8),
            if (_primaryHabit != null)
              DropdownButtonFormField<Habit>(
                initialValue: _secondaryHabit,
                hint: const Text('Choose a second habit'),
                items: _allHabits
                    .where((h) => h != _primaryHabit)
                    .map(
                      (habit) => DropdownMenuItem(
                        value: habit,
                        child: Text(habit.name),
                      ),
                    )
                    .toList(),
                onChanged: (habit) {
                  if (habit != null) _initialiseHabitValues(habit, 'secondary');
                },
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),

            const SizedBox(height: 24),

            /// Primary habit analytics
            if (_primaryHabit != null)
              _buildHabitAnalyticsCard(
                habit: _primaryHabit!,
                totalCompletions: _primaryTotalCompletions,
                averageValue: _primaryAverageValue,
                averageTime: _primaryAverageTime,
              ),

            /// Secondary habit analytics
            if (_secondaryHabit != null)
              _buildHabitAnalyticsCard(
                habit: _secondaryHabit!,
                totalCompletions: _secondaryTotalCompletions,
                averageValue: _secondaryAverageValue,
                averageTime: _secondaryAverageTime,
              ),

            /// Comparison section
            if (_primaryHabit != null && _secondaryHabit != null) ...[
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              const Text(
                'Comparison Summary',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                comparisonSummaryText,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// -----------------------------
  /// HABIT ANALYTICS CARD (UI)
  /// -----------------------------
  Widget _buildHabitAnalyticsCard({
    required Habit habit,
    required int totalCompletions,
    required double averageValue,
    required String averageTime,
  }) {
    String averageLabel;

    switch (habit.habit_type) {
      case 'repeating action':
        averageLabel = 'Average Completion Rate';
        break;
      case 'percentage':
        averageLabel = 'Average Percentage';
        break;
      case 'journal':
        averageLabel = 'Average Word Count';
        break;
      default:
        averageLabel = 'Average';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              habit.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _buildStatRow('Total Completions', '$totalCompletions'),
            _buildStatRow(
              averageLabel,
              habit.habit_type == 'journal'
                  ? averageValue.toStringAsFixed(1)
                  : '${averageValue.toStringAsFixed(1)}%',
            ),
            _buildStatRow('Average Completion Time', averageTime),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
=======
I want to create a screen for analytics called 'HabitAnalytics', with constructor const HabitAnalytics(required this.profile, super.key). Here, the user should be able to select one habit from a dropdown list, and when selected the user is also able to select a second habit (however, this is optional). After selecting a habit, below where they selected the user should be able to see: how many times they've completed it in total, average % of the time they complete it for habits of type 'repeating action' (habit.habit_type == 'repeating action'), average percentage for percentage habits (habit.habit_type == 'percentage'), average word count for habits of type 'journal' (habit.habit_type == 'journal') and the average time at which they completed the habit. If both habits are selected, they should be able to see the data for both simultaneously on opposite sides of the screen. However, when two are selected, below there should be a section which states a string which I provide. All of the text described should have variables which I can easily edit so that I can setState() with the appropriate information.
*/
>>>>>>> dcc976ddbb9ecabbedc01b3f21e6ad21e59e04ef
