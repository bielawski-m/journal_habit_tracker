import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:habit_journal_tracker/models/habit.dart';
import 'package:habit_journal_tracker/models/routine.dart';
import 'package:habit_journal_tracker/screens/habit_screen/habit_entry_edit.dart';
import 'package:habit_journal_tracker/services/routines_screen/routine_session_repository.dart';

class RoutineSession extends StatefulWidget {
  const RoutineSession({required this.routine, super.key});

  final Routine routine;

  @override
  State<RoutineSession> createState() => _RoutineSessionState();
}

class _RoutineSessionState extends State<RoutineSession>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  late Animation<double> _progressAnimation;
  int _remainingSeconds = 0;

  final RoutineSessionRepository _repository = RoutineSessionRepository();
  Queue<MapEntry<Habit, int>> _habitQueue = Queue();
  late Routine routine = widget.routine;

  MapEntry<Habit, int>? get _currentHabit =>
      _habitQueue.isNotEmpty ? _habitQueue.first : null;

  void _onHabitCompleted() async {
    String date = _repository.getDate();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HabitEntryEdit(_habitQueue.first.key, date),
      ),
    );

    _timerController.stop();
    _habitQueue.removeFirst();

    setState(() {});
  }

  void initialiseVariables() async {
    Queue<MapEntry<Habit, int>> habitQueue = await _repository.getHabitQueue(
      routine,
    );
    setState(() {
      _habitQueue = habitQueue;
    });
  }

  void startCountdown({
    required int durationSeconds,
    VoidCallback? onFinished,
  }) {
    _timerController.stop();
    _timerController.reset();

    setState(() {
      _remainingSeconds = durationSeconds;
    });

    _timerController.duration = Duration(seconds: durationSeconds);

    _timerController.addListener(() {
      final secondsLeft = (durationSeconds * (1 - _timerController.value))
          .ceil();

      if (secondsLeft != _remainingSeconds) {
        setState(() {
          _remainingSeconds = secondsLeft;
        });
      }
    });

    _timerController.forward().whenComplete(() {
      onFinished?.call(); // 👈 hook for your next screen / dequeue logic
    });
  }

  @override
  void initState() {
    super.initState();
    initialiseVariables();

    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1), // placeholder, overridden later
    );

    _progressAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(_timerController);
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentHabit;

    return Scaffold(
      appBar: AppBar(title: const Text('Routine Session'), centerTitle: true),
      body: SafeArea(
        child: current == null
            ? _buildFinishedState()
            : _buildActiveHabit(context, current),
      ),
    );
  }

  Widget _buildActiveHabit(BuildContext context, MapEntry<Habit, int> entry) {
    final habit = entry.key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_timerController.isAnimating) {
        startCountdown(
          durationSeconds: entry.value,
          onFinished: () {
            // UI placeholder:
            // navigate to completion screen
            // dequeue habit
          },
        );
      }
    });

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Habit name
          Column(
            children: [
              const Text(
                'Current Habit',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                habit.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // Timer
          Column(
            children: [
              AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  return SizedBox(
                    width: 220,
                    height: 220,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 150,
                          width: 150,
                          child: CircularProgressIndicator(
                            value: _progressAnimation.value,
                            strokeWidth: 8,

                            backgroundColor: Colors.grey.shade300,
                          ),
                        ),
                        Text(
                          _formatDuration(_remainingSeconds),
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),
              const Text(
                'Timer running...',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),

          // Action button
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    // UI placeholder:
                    // 1. Navigate to habit completion screen
                    // 2. On pop → dequeue habit
                    // 3. Load next habit
                    _onHabitCompleted();
                  },
                  child: const Text('Continue', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${_habitQueue.length - 1} habits remaining',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinishedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 72,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            const Text(
              'Routine Complete',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'You’ve completed all habits in this routine.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  // UI-only exit
                },
                child: const Text('Finish'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
