import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:muse/app/chat_store.dart';
import 'package:muse/app/settings.dart';
import 'package:muse/data/muse_data.dart';
import 'package:muse/models/chat_models.dart';

class ChatSidebar extends StatelessWidget {
  const ChatSidebar({super.key, this.onNavigate});

  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = ChatStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final grouped = <String, List<Conversation>>{};
        for (final conversation in store.conversations) {
          grouped.putIfAbsent(MuseData.section(conversation.updated), () => []).add(conversation);
        }
        return Sidebar(
          width: 256,
          isBordered: false,
          backgroundColor: colors.background,
          header: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 10, 8),
            child: Row(
              spacing: 4,
              children: [
                const Expanded(
                  child: User(
                    avatarName: MuseData.userName,
                    size: SizeToken.sm,
                    name: Text(MuseData.userName),
                    description: Text(MuseData.userEmail),
                  ),
                ),
                IconButton(
                  variant: ButtonVariant.ghost,
                  size: ButtonSize.sm,
                  semanticLabel: context.isDark ? 'Switch to light mode' : 'Switch to dark mode',
                  onPressed: () => Settings.instance.toggleBrightness(context.theme.brightness),
                  icon: HugeIcon(
                    icon: context.isDark
                        ? HugeIcons.strokeRoundedSun03
                        : HugeIcons.strokeRoundedMoon02,
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              _Row(
                icon: HugeIcons.strokeRoundedPencilEdit02,
                label: 'New chat',
                isSelected: store.active == null,
                onTap: () {
                  store.newChat();
                  onNavigate?.call();
                },
              ),
              _Row(
                icon: HugeIcons.strokeRoundedBookOpen01,
                label: 'Prompt library',
                onTap: () => ToastManager.show(
                  context,
                  title: const Text('The prompt library is coming soon'),
                ),
              ),
              _Row(
                icon: HugeIcons.strokeRoundedCompass01,
                label: 'Explore',
                onTap: () =>
                    ToastManager.show(context, title: const Text('Explore is coming soon')),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Separator(),
              ),
              for (final entry in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: JadeText(entry.key, style: context.text.xs.copyWith(color: colors.muted)),
                ),
                for (final conversation in entry.value)
                  _ConversationRow(
                    conversation: conversation,
                    isSelected: store.active?.id == conversation.id,
                    onTap: () {
                      store.open(conversation);
                      onNavigate?.call();
                    },
                  ),
              ],
            ],
          ),
          footer: Padding(
            padding: const EdgeInsets.all(12),
            child: Surface(
              color: colors.surface,
              radius: RadiusToken.r2xl,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Row(
                    children: [
                      Expanded(child: JadeText('Monthly usage', style: context.text.sm)),
                      JadeText('68%', style: context.text.xs.copyWith(color: colors.muted)),
                    ],
                  ),
                  const ProgressBar(value: 0.68, size: SizeToken.sm),
                  JadeText('Resets on Dec 1', style: context.text.xs.copyWith(color: colors.muted)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  final List<List<dynamic>> icon;
  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        isSelected: isSelected,
        radius: RadiusToken.xl,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        leading: HugeIcon(icon: icon, size: 18, color: context.colors.foreground),
        title: Text(label, style: context.text.sm),
        onTap: onTap,
      ),
    );
  }
}

class _ConversationRow extends StatelessWidget {
  const _ConversationRow({
    required this.conversation,
    required this.isSelected,
    required this.onTap,
  });

  final Conversation conversation;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = ChatStore.instance;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        isSelected: isSelected,
        radius: RadiusToken.xl,
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        leading: HugeIcon(
          icon: HugeIcons.strokeRoundedBubbleChat,
          size: 16,
          color: context.colors.muted,
        ),
        title: Text(
          conversation.title,
          style: context.text.sm,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Dropdown(
          placement: PlacementToken.bottomRight,
          minWidth: 180,
          trigger: IconButton(
            variant: ButtonVariant.ghost,
            size: ButtonSize.sm,
            semanticLabel: 'Options for ${conversation.title}',
            onPressed: null,
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedMoreHorizontal),
          ),
          items: [
            DropdownItem(
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedEdit02, size: 16),
              label: const Text('Rename'),
              onTap: () => _rename(context),
            ),
            DropdownItem(
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedShare08, size: 16),
              label: const Text('Share'),
              onTap: () => ToastManager.show(context, title: const Text('Link copied')),
            ),
            const DropdownSeparator(),
            DropdownItem(
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedDelete02, size: 16),
              label: const Text('Delete'),
              variant: DropdownItemVariant.danger,
              onTap: () {
                store.delete(conversation);
                ToastManager.show(context, title: Text('Deleted “${conversation.title}”'));
              },
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }

  Future<void> _rename(BuildContext context) async {
    final controller = TextEditingController(text: conversation.title);
    final title = await showDialog<String>(
      context: context,
      builder: (dialog) => Dialog(
        title: const Text('Rename chat'),
        body: Input(
          controller: controller,
          autofocus: true,
          onSubmitted: (value) => Navigator.pop(dialog, value),
        ),
        footer: DialogActions(
          children: [
            Button.ghost(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
            Button.primary(
              onPressed: () => Navigator.pop(dialog, controller.text),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (title != null && title.trim().isNotEmpty) {
      ChatStore.instance.rename(conversation, title.trim());
    }
  }
}
