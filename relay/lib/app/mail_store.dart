import 'package:jade_ui/jade_ui.dart';

import 'package:relay/data/relay_data.dart';
import 'package:relay/models/mail_models.dart';

class MailStore extends ChangeNotifier {
  MailStore._();

  static final instance = MailStore._();

  final List<Mail> _mails = List.of(RelayData.mails);
  Folder _folder = Folder.inbox;
  MailLabel? _label;
  String _query = '';
  bool _unreadOnly = false;
  String? _selectedId;

  Folder get folder => _folder;
  MailLabel? get label => _label;
  String get query => _query;
  bool get unreadOnly => _unreadOnly;

  Mail? get selected {
    for (final mail in _mails) {
      if (mail.id == _selectedId) return mail;
    }
    return null;
  }

  List<Mail> get visible {
    final query = _query.trim().toLowerCase();
    return _mails.where((mail) {
      final inFolder = switch (_folder) {
        Folder.starred => mail.starred && mail.folder != Folder.trash,
        _ => mail.folder == _folder,
      };
      if (!inFolder) return false;
      if (_label != null && !mail.labels.contains(_label)) return false;
      if (_unreadOnly && !mail.unread) return false;
      if (query.isEmpty) return true;
      return mail.subject.toLowerCase().contains(query) ||
          mail.from.name.toLowerCase().contains(query) ||
          mail.body.toLowerCase().contains(query);
    }).toList()..sort((a, b) => b.sent.compareTo(a.sent));
  }

  int count(Folder folder) {
    return switch (folder) {
      Folder.inbox => _mails.where((mail) => mail.folder == Folder.inbox && mail.unread).length,
      Folder.drafts => _mails.where((mail) => mail.folder == Folder.drafts).length,
      _ => 0,
    };
  }

  int labelCount(MailLabel label) {
    return _mails
        .where((mail) => mail.labels.contains(label) && mail.folder != Folder.trash)
        .length;
  }

  void openFolder(Folder folder) {
    _folder = folder;
    _label = null;
    _selectedId = null;
    notifyListeners();
  }

  void openLabel(MailLabel label) {
    _folder = Folder.inbox;
    _label = label;
    _selectedId = null;
    notifyListeners();
  }

  @visibleForTesting
  void reset() {
    _mails
      ..clear()
      ..addAll(RelayData.mails);
    _folder = Folder.inbox;
    _label = null;
    _query = '';
    _unreadOnly = false;
    _selectedId = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedId = null;
    notifyListeners();
  }

  int get selectedIndex => visible.indexWhere((mail) => mail.id == _selectedId);

  void step(int delta) {
    final list = visible;
    final index = selectedIndex + delta;
    if (index < 0 || index >= list.length) return;
    select(list[index]);
  }

  set query(String value) {
    _query = value;
    notifyListeners();
  }

  set unreadOnly(bool value) {
    _unreadOnly = value;
    notifyListeners();
  }

  void select(Mail mail) {
    _selectedId = mail.id;
    _replace(mail.id, (mail) => mail.copyWith(unread: false));
  }

  void toggleStar(Mail mail) => _replace(mail.id, (mail) => mail.copyWith(starred: !mail.starred));

  void markUnread(Mail mail) => _replace(mail.id, (mail) => mail.copyWith(unread: true));

  void move(Mail mail, Folder folder) {
    final list = visible;
    final index = list.indexWhere((item) => item.id == mail.id);
    _replace(mail.id, (mail) => mail.copyWith(folder: folder));
    if (_selectedId == mail.id) {
      final next = visible;
      _selectedId = next.isEmpty ? null : next[index.clamp(0, next.length - 1)].id;
      notifyListeners();
    }
  }

  void restore(Mail mail) => _replace(mail.id, (_) => mail);

  void send({required List<Person> to, required String subject, required String body}) {
    _mails.add(
      Mail(
        id: 'sent-${DateTime.now().microsecondsSinceEpoch}',
        from: RelayData.me,
        to: to,
        subject: subject.isEmpty ? '(no subject)' : subject,
        body: body,
        sent: RelayData.now,
        folder: Folder.sent,
      ),
    );
    notifyListeners();
  }

  void _replace(String id, Mail Function(Mail mail) change) {
    final index = _mails.indexWhere((mail) => mail.id == id);
    if (index < 0) return;
    _mails[index] = change(_mails[index]);
    notifyListeners();
  }
}
