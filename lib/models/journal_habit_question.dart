// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Journal_Habit_Question implements DataModel {
  final String question_id;
  final String habit_id;
  final String question_text;
  final int question_order;

  Journal_Habit_Question({
    required this.question_id,
    required this.habit_id,
    required this.question_text,
    required this.question_order,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'question_id': question_id,
      'habit_id': habit_id,
      'question_text': question_text,
      'question_order': question_order,
    };
  }

  @override
  factory Journal_Habit_Question.fromMap(Map<String, dynamic> map) {
    return Journal_Habit_Question(
      question_id: map['question_id'],
      habit_id: map['habit_id'],
      question_text: map['question_text'],
      question_order: map['question_order'],
    );
  }
}
