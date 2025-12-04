// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Sync_Queue implements DataModel {
  final int queue_id;
  final String table_name;
  final String attribute_name;
  final String attribute_id;
  final String action;
  final String action_timestamp;

  Sync_Queue({
    required this.queue_id,
    required this.table_name,
    required this.attribute_name,
    required this.attribute_id,
    required this.action,
    required this.action_timestamp,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'queue_id': queue_id,
      'table_name': table_name,
      'attribute_name': attribute_name,
      'attribute_id': attribute_id,
      'action': action,
      'action_timestamp': action_timestamp,
    };
  }

  @override
  factory Sync_Queue.fromMap(Map<String, dynamic> map) {
    return Sync_Queue(
      queue_id: map['queue_id'],
      table_name: map['table_name'],
      attribute_name: map['attribute_name'],
      attribute_id: map['attribute_id'],
      action: map['action'],
      action_timestamp: map['action_timestamp'],
    );
  }
}
