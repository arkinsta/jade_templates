import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:muse/app/chat_store.dart';
import 'package:muse/data/muse_data.dart';
import 'package:muse/ui/chat/message_view.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.onToggleSidebar, required this.sidebarLabel});

  final VoidCallback onToggleSidebar;
  final String sidebarLabel;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _scroll = ScrollController();
  final _prompt = TextEditingController();
  final _store = ChatStore.instance;
  String? _lastId;
  int _lastLength = 0;

  @override
  void initState() {
    super.initState();
    _store.addListener(_follow);
  }

  @override
  void dispose() {
    _store.removeListener(_follow);
    _scroll.dispose();
    _prompt.dispose();
    super.dispose();
  }

  void _follow() {
    final conversation = _store.active;
    final length =
        conversation?.messages.fold<int>(
          0,
          (sum, message) => sum + message.parts.length + message.plainText.length,
        ) ??
        0;
    final switched = conversation?.id != _lastId;
    _lastId = conversation?.id;
    final grew = length > _lastLength;
    _lastLength = length;
    if (!switched && !grew) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final target = _scroll.position.maxScrollExtent;
      if (switched) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    _store.send(text);
    _prompt.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final conversation = _store.active;
        return ColoredBox(
          color: colors.background,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                  child: Row(
                    spacing: 6,
                    children: [
                      IconButton(
                        variant: ButtonVariant.ghost,
                        size: ButtonSize.sm,
                        semanticLabel: widget.sidebarLabel,
                        onPressed: widget.onToggleSidebar,
                        icon: const HugeIcon(icon: HugeIcons.strokeRoundedSidebarLeft),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            JadeText(
                              conversation?.title ?? 'New chat',
                              style: context.text.sm,
                              weight: FontWeight.w500,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            JadeText(
                              conversation == null
                                  ? _store.model
                                  : MuseData.updated(conversation.updated),
                              style: context.text.xs.copyWith(color: colors.muted),
                            ),
                          ],
                        ),
                      ),
                      if (conversation != null) ...[
                        if (!isMobile)
                          Button.ghost(
                            size: ButtonSize.sm,
                            onPressed: () => ToastManager.show(
                              context,
                              title: const Text('Search is coming soon'),
                            ),
                            leading: const SearchIcon(),
                            child: const Text('Search'),
                          ),
                        Button.primary(
                          size: ButtonSize.sm,
                          onPressed: () => ToastManager.show(
                            context,
                            title: const Text('Share link copied'),
                            description: const Text('Anyone with the link can view this chat.'),
                          ),
                          leading: const HugeIcon(icon: HugeIcons.strokeRoundedShare08),
                          child: const Text('Share'),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: conversation == null
                      ? _Welcome(onPick: _send)
                      : ListView.builder(
                          controller: _scroll,
                          padding: EdgeInsets.fromLTRB(
                            isMobile ? 16 : 24,
                            16,
                            isMobile ? 16 : 24,
                            24,
                          ),
                          itemCount: conversation.messages.length,
                          itemBuilder: (context, index) => Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 24),
                                child: MessageView(
                                  message: conversation.messages[index],
                                  isLast: index == conversation.messages.length - 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(isMobile ? 12 : 24, 0, isMobile ? 12 : 24, 8),
                      child: Column(
                        spacing: 8,
                        children: [
                          Theme(
                            data: context.theme.copyWith(
                              colors: colors.copyWith(surfaceSecondary: colors.surface),
                            ),
                            child: PromptInput(
                              controller: _prompt,
                              compact: false,
                              placeholder: 'Ask Muse anything…',
                              status: switch (_store.status) {
                                ChatStatus.ready => PromptInputStatus.ready,
                                ChatStatus.thinking => PromptInputStatus.submitted,
                                ChatStatus.streaming => PromptInputStatus.streaming,
                              },
                              onSubmitted: _send,
                              onStop: _store.stop,
                              actions: [
                                IconButton(
                                  variant: ButtonVariant.ghost,
                                  size: ButtonSize.sm,
                                  semanticLabel: 'Attach a file',
                                  onPressed: () => ToastManager.show(
                                    context,
                                    title: const Text('Attachments are disabled in the demo'),
                                  ),
                                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedAttachment01),
                                ),
                                Dropdown(
                                  placement: PlacementToken.top,
                                  minWidth: 200,
                                  selectionMode: DropdownSelectionMode.single,
                                  selectedKeys: {_store.model},
                                  onSelectionChanged: (keys) {
                                    if (keys.isNotEmpty) _store.setModel(keys.first);
                                  },
                                  trigger: Button.secondary(
                                    size: ButtonSize.sm,
                                    onPressed: null,
                                    leading: const HugeIcon(icon: HugeIcons.strokeRoundedSparkles),
                                    trailing: const ChevronDownIcon(),
                                    child: Text(_store.model),
                                  ),
                                  items: [
                                    for (final model in MuseData.models)
                                      DropdownItem(id: model, label: Text(model)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          JadeText(
                            'Muse can make mistakes. Check important information.',
                            style: context.text.xs.copyWith(color: colors.muted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            spacing: 8,
            children: [
              Surface(
                color: colors.accent.soft,
                radius: RadiusToken.full,
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedSparkles,
                  size: 22,
                  color: colors.accent.softForeground,
                ),
              ),
              const SizedBox(height: 8),
              JadeText(
                'Good afternoon, ${MuseData.userName.split(' ').first}',
                style: context.text.h4,
                textAlign: TextAlign.center,
              ),
              JadeText(
                'Ask a question, paste a draft, or pick a starting point.',
                style: context.text.sm.copyWith(color: colors.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Grid(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final (title, detail) in MuseData.suggestions)
                    Col(
                      span: 12,
                      sm: 6,
                      child: Card(
                        isPressable: true,
                        onPressed: () => onPick(title),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            JadeText(title, style: context.text.sm),
                            JadeText(detail, style: context.text.xs.copyWith(color: colors.muted)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
