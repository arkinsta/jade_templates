import 'package:jade_ui/jade_ui.dart';

enum Folder {
  inbox('Inbox'),
  starred('Starred'),
  sent('Sent'),
  drafts('Drafts'),
  archive('Archive'),
  trash('Trash');

  const Folder(this.label);

  final String label;
}

class MailLabel {
  const MailLabel(this.name, this.color);

  final String name;
  final ColorRoleToken color;
}

class Person {
  const Person({required this.name, required this.email});

  final String name;
  final String email;
}

class Attachment {
  const Attachment({required this.name, required this.size});

  final String name;
  final String size;

  String get extension => name.split('.').last.toUpperCase();
}

class Mail {
  const Mail({
    required this.id,
    required this.from,
    required this.to,
    required this.subject,
    required this.body,
    required this.sent,
    required this.folder,
    this.labels = const [],
    this.unread = false,
    this.starred = false,
    this.attachments = const [],
  });

  final String id;
  final Person from;
  final List<Person> to;
  final String subject;
  final String body;
  final DateTime sent;
  final Folder folder;
  final List<MailLabel> labels;
  final bool unread;
  final bool starred;
  final List<Attachment> attachments;

  String get preview => body.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  Mail copyWith({Folder? folder, bool? unread, bool? starred}) {
    return Mail(
      id: id,
      from: from,
      to: to,
      subject: subject,
      body: body,
      sent: sent,
      folder: folder ?? this.folder,
      labels: labels,
      unread: unread ?? this.unread,
      starred: starred ?? this.starred,
      attachments: attachments,
    );
  }
}
