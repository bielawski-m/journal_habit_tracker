// ignore_for_file: non_constant_identifier_names, camel_case_types

class Journal_Habit_Question {
  final String question_id;
  final String habit_id;
  final String question_text;
  final Int question_order;

  const Journal_Habit_Question({
    required this.question_id,
    required this.habit_id,
    required this.question_text,
    required this.question_order,
  });
}
