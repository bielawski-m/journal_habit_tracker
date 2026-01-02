// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Manual_Notification_Day implements DataModel {
  final String notification_day_id;
  final String notification_id;
  final int? notification_service_id;
  final String day_of_week;

  Manual_Notification_Day({
    required this.notification_day_id,
    required this.notification_id,
    this.notification_service_id,
    required this.day_of_week,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'notification_day_id': notification_day_id,
      'notification_id': notification_id,
      'notification_service_id': notification_service_id,
      'day_of_week': day_of_week,
    };
  }

  @override
  factory Manual_Notification_Day.fromMap(Map<String, dynamic> map) {
    return Manual_Notification_Day(
      notification_day_id: map['notification_day_id'],
      notification_id: map['notification_id'],
      notification_service_id: map['notification_service_id'],
      day_of_week: map['day_of_week'],
    );
  }
}
