// ignore_for_file: non_constant_identifier_names, camel_case_types

class Entry_Attachment {
  final String attachment_id;
  final String entry_id;
  final String attachment_type;
  final String attachment_url;

  const Entry_Attachment({
    required this.attachment_id,
    required this.entry_id,
    required this.attachment_type,
    required this.attachment_url,
  });

  Map<String, Object?> toMap() {
    return {
      'attachment_id:': attachment_id,
      'entry_id': entry_id,
      'attachment_type': attachment_type,
      'attachment_url': attachment_url,
    };
  }
}
