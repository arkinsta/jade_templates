enum Role { user, assistant }

enum Reaction { none, up, down }

sealed class Part {
  const Part();
}

class TextPart extends Part {
  const TextPart(this.markdown);

  final String markdown;
}

class ToolPart extends Part {
  const ToolPart({required this.title, required this.steps});

  final String title;
  final List<String> steps;
}

class ChartPart extends Part {
  const ChartPart({required this.title, required this.caption, required this.bars});

  final String title;
  final String caption;
  final List<(String, double)> bars;
}

class TablePart extends Part {
  const TablePart({required this.columns, required this.rows});

  final List<String> columns;
  final List<List<String>> rows;
}

class SourcesPart extends Part {
  const SourcesPart(this.sources);

  final List<(String, String)> sources;
}

class Message {
  const Message({
    required this.id,
    required this.role,
    required this.parts,
    this.reaction = Reaction.none,
  });

  final String id;
  final Role role;
  final List<Part> parts;
  final Reaction reaction;

  String get plainText => parts.whereType<TextPart>().map((part) => part.markdown).join('\n\n');

  Message copyWith({List<Part>? parts, Reaction? reaction}) {
    return Message(
      id: id,
      role: role,
      parts: parts ?? this.parts,
      reaction: reaction ?? this.reaction,
    );
  }
}

class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.updated,
    required this.messages,
  });

  final String id;
  final String title;
  final DateTime updated;
  final List<Message> messages;

  Conversation copyWith({String? title, DateTime? updated, List<Message>? messages}) {
    return Conversation(
      id: id,
      title: title ?? this.title,
      updated: updated ?? this.updated,
      messages: messages ?? this.messages,
    );
  }
}
