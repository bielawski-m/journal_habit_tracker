// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Journal_Question_Entry implements DataModel {
  final String journal_question_entry_id;
  final String entry_id;
  final String question_id;
  final String response_text;
  final int response_order;

  Journal_Question_Entry({
    required this.journal_question_entry_id,
    required this.entry_id,
    required this.question_id,
    required this.response_text,
    required this.response_order,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'journal_question_entry_id': journal_question_entry_id,
      'entry_id': entry_id,
      'question_id': question_id,
      'response_text': response_text,
      'response_order': response_order,
    };
  }

  @override
  factory Journal_Question_Entry.fromMap(Map<String, dynamic> map) {
    return Journal_Question_Entry(
      journal_question_entry_id: map['journal_question_entry_id'],
      entry_id: map['entry_id'],
      question_id: map['question_id'],
      response_text: map['response_text'],
      response_order: map['response_order'],
    );
  }
}
