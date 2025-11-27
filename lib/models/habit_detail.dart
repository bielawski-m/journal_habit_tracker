// ignore_for_file: non_constant_identifier_names, camel_case_types

class Habit_Detail {
  final String habit_id;
  final int is_widgetable;
  final int is_timed;
  final int is_archived;
  final int completions_goal;
  final String notifications_type;

  const Habit_Detail({
    required this.habit_id,
    required this.is_timed,
    required this.is_archived,
    required this.is_widgetable,
    required this.completions_goal,
    required this.notifications_type,
  });
}
