// ignore_for_file: non_constant_identifier_names, camel_case_types

import 'package:habit_journal_tracker/models/data_model.dart';

class Entry_Attachment implements DataModel {
  final String attachment_id;
  final String entry_id;
  final String attachment_type;
  final String attachment_url;

  Entry_Attachment({
    required this.attachment_id,
    required this.entry_id,
    required this.attachment_type,
    required this.attachment_url,
  });

  @override
  Map<String, Object?> toMap() {
    return {
      'attachment_id': attachment_id,
      'entry_id': entry_id,
      'attachment_type': attachment_type,
      'attachment_url': attachment_url,
    };
  }

  @override
  factory Entry_Attachment.fromMap(Map<String, dynamic> map) {
    return Entry_Attachment(
      attachment_id: map['attachment_id'],
      entry_id: map['entry_id'],
      attachment_type: map['attachment_type'],
      attachment_url: map['attachment_url'],
    );
  }
}
