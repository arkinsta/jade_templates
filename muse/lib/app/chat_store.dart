import 'dart:async';

import 'package:jade_ui/jade_ui.dart';

import 'package:muse/data/muse_data.dart';
import 'package:muse/models/chat_models.dart';

enum ChatStatus { ready, thinking, streaming }

class ChatStore extends ChangeNotifier {
  ChatStore._();

  static final instance = ChatStore._();

  final List<Conversation> _conversations = List.of(MuseData.conversations);
  String? _activeId = MuseData.conversations.first.id;
  ChatStatus _status = ChatStatus.ready;
  String model = MuseData.models.first;
  Timer? _timer;
  int _ids = 0;

  ChatStatus get status => _status;

  List<Conversation> get conversations =>
      List.of(_conversations)..sort((a, b) => b.updated.compareTo(a.updated));

  Conversation? get active {
    for (final conversation in _conversations) {
      if (conversation.id == _activeId) return conversation;
    }
    return null;
  }

  void open(Conversation conversation) {
    stop();
    _activeId = conversation.id;
    notifyListeners();
  }

  void newChat() {
    stop();
    _activeId = null;
    notifyListeners();
  }

  void setModel(String value) {
    model = value;
    notifyListeners();
  }

  void rename(Conversation conversation, String title) {
    _update(conversation.id, (item) => item.copyWith(title: title));
  }

  void delete(Conversation conversation) {
    if (conversation.id == _activeId) newChat();
    _conversations.removeWhere((item) => item.id == conversation.id);
    notifyListeners();
  }

  void react(Message message, Reaction reaction) {
    final conversation = active;
    if (conversation == null) return;
    _update(
      conversation.id,
      (item) => item.copyWith(
        messages: [
          for (final entry in item.messages)
            entry.id == message.id
                ? entry.copyWith(reaction: entry.reaction == reaction ? Reaction.none : reaction)
                : entry,
        ],
      ),
    );
  }

  void send(String prompt) {
    final text = prompt.trim();
    if (text.isEmpty || _status != ChatStatus.ready) return;
    var conversation = active;
    if (conversation == null) {
      conversation = Conversation(
        id: 'chat-${_ids++}',
        title: text.length > 36 ? '${text.substring(0, 36).trimRight()}…' : text,
        updated: MuseData.now,
        messages: const [],
      );
      _conversations.add(conversation);
      _activeId = conversation.id;
    }
    final user = Message(id: 'm-${_ids++}', role: Role.user, parts: [TextPart(text)]);
    _update(
      conversation.id,
      (item) => item.copyWith(messages: [...item.messages, user], updated: MuseData.now),
    );
    _respond(conversation.id, MuseData.replyFor(text));
  }

  void regenerate() {
    final conversation = active;
    if (conversation == null || _status != ChatStatus.ready) return;
    final lastUser = conversation.messages.lastWhere((message) => message.role == Role.user);
    final keep = conversation.messages.sublist(0, conversation.messages.indexOf(lastUser) + 1);
    _update(conversation.id, (item) => item.copyWith(messages: keep));
    _respond(conversation.id, MuseData.replyFor(lastUser.plainText));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    if (_status != ChatStatus.ready) {
      _status = ChatStatus.ready;
      notifyListeners();
    }
  }

  void _respond(String conversationId, List<Part> reply) {
    final id = 'm-${_ids++}';
    _status = ChatStatus.thinking;
    _update(
      conversationId,
      (item) => item.copyWith(
        messages: [
          ...item.messages,
          Message(id: id, role: Role.assistant, parts: const []),
        ],
      ),
    );

    var partIndex = 0;
    var wordIndex = 0;
    final shown = <Part>[];
    var ticks = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 35), (timer) {
      ticks++;
      if (ticks < 20) return;
      _status = ChatStatus.streaming;
      if (partIndex >= reply.length) {
        stop();
        return;
      }
      final part = reply[partIndex];
      if (part is TextPart) {
        final words = part.markdown.split(' ');
        wordIndex = (wordIndex + 2).clamp(0, words.length);
        final partial = TextPart(words.take(wordIndex).join(' '));
        if (shown.length > partIndex) {
          shown[partIndex] = partial;
        } else {
          shown.add(partial);
        }
        if (wordIndex >= words.length) {
          partIndex++;
          wordIndex = 0;
        }
      } else {
        shown.add(part);
        partIndex++;
      }
      _update(
        conversationId,
        (item) => item.copyWith(
          messages: [
            for (final message in item.messages)
              message.id == id ? message.copyWith(parts: List.of(shown)) : message,
          ],
        ),
      );
    });
  }

  void _update(String id, Conversation Function(Conversation item) change) {
    final index = _conversations.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _conversations[index] = change(_conversations[index]);
    notifyListeners();
  }

  @visibleForTesting
  void reset() {
    stop();
    _conversations
      ..clear()
      ..addAll(MuseData.conversations);
    _activeId = MuseData.conversations.first.id;
  }
}
