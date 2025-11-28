// ignore_for_file: non_constant_identifier_names, camel_case_types

class Journal_Question_Entry {
  final String entry_id;
  final String question_id;
  final String response_text;
  final int response_order;

  const Journal_Question_Entry({
    required this.entry_id,
    required this.question_id,
    required this.response_text,
    required this.response_order,
  });
}
