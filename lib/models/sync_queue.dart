// ignore_for_file: non_constant_identifier_names, camel_case_types

class Sync_Queue {
  final int queue_id;
  final String table_name;
  final String attribute_name;
  final String attribute_id;
  final String action;
  final String action_timestamp;

  const Sync_Queue({
    required this.queue_id,
    required this.table_name,
    required this.attribute_name,
    required this.attribute_id,
    required this.action,
    required this.action_timestamp,
  });
}
