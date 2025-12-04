// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Percentage_Habit_Detail implements DataModel {
  final String habit_id;
  final int percentage_out_of;

  Percentage_Habit_Detail({
    required this.habit_id,
    required this.percentage_out_of,
  });

  @override
  Map<String, Object?> toMap() {
    return {'habit_id': habit_id, 'percentage_out_of': percentage_out_of};
  }

  @override
  factory Percentage_Habit_Detail.fromMap(Map<String, dynamic> map) {
    return Percentage_Habit_Detail(
      habit_id: map['habit_id'],
      percentage_out_of: map['percentage_out_of'],
    );
  }
}
