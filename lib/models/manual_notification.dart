// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Manual_Notification implements DataModel {
  final String notification_id;
  final String habit_id;
  final int time_of_day;

  Manual_Notification({
    required this.notification_id,
    required this.habit_id,
    required this.time_of_day,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'notification_id': notification_id,
      'habit_id': habit_id,
      'time_of_day': time_of_day,
    };
  }

  @override
  factory Manual_Notification.fromMap(Map<String, dynamic> map) {
    return Manual_Notification(
      notification_id: map['notification_id'],
      habit_id: map['habit_id'],
      time_of_day: map['time_of_day'],
    );
  }
}
