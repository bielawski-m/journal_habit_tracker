// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Notification implements DataModel {
  final String notification_id;
  final String habit_id;
  final String notification_type;
  final int time_of_day;

  Notification({
    required this.notification_id,
    required this.habit_id,
    required this.notification_type,
    required this.time_of_day,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'notification_id': notification_id,
      'habit_id': habit_id,
      'notification_type': notification_type,
      'time_of_day': time_of_day,
    };
  }

  @override
  factory Notification.fromMap(Map<String, dynamic> map) {
    return Notification(
      notification_id: map['notification_id'],
      habit_id: map['habit_id'],
      notification_type: map['notification_type'],
      time_of_day: map['time_of_day'],
    );
  }
}
