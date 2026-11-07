import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:relay/app/mail_store.dart';
import 'package:relay/data/relay_data.dart';
import 'package:relay/models/mail_models.dart';
import 'package:relay/ui/sidebar/mail_sidebar.dart';

class MailList extends StatelessWidget {
  const MailList({super.key, required this.onOpen, this.highlightSelection = true});

  final ValueChanged<Mail> onOpen;
  final bool highlightSelection;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = MailStore.instance;
    final mails = store.visible;
    final title = store.label?.name ?? store.folder.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: SearchField(
            size: SizeToken.sm,
            variant: FieldVariant.soft,
            placeholder: 'Search…',
            onQueryChanged: (value) => store.query = value,
          ),
        ),
        Expanded(
          child: mails.isEmpty
              ? EmptyState(
                  leading: HugeIcon(
                    icon: HugeIcons.strokeRoundedInbox,
                    size: 28,
                    color: colors.muted,
                  ),
                  title: Text(store.query.isEmpty ? 'Nothing in $title' : 'No results'),
                  description: Text(
                    store.query.isEmpty
                        ? 'Messages you move here will show up in this list.'
                        : 'Try different words or search another folder.',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 96),
                  itemCount: mails.length,
                  itemBuilder: (context, index) => MailRow(
                    mail: mails[index],
                    isSelected: highlightSelection && store.selected?.id == mails[index].id,
                    onTap: () => onOpen(mails[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

class MailRow extends StatefulWidget {
  const MailRow({super.key, required this.mail, required this.isSelected, required this.onTap});

  final Mail mail;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<MailRow> createState() => _MailRowState();
}

class _MailRowState extends State<MailRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mail = widget.mail;
    final outgoing = mail.folder == Folder.sent || mail.folder == Folder.drafts;
    final sender = outgoing
        ? 'To ${mail.to.map((person) => person.name.split(' ').first).join(', ')}'
        : mail.from.name;
    final person = outgoing ? mail.to.first.name : mail.from.name;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Semantics(
            button: true,
            selected: widget.isSelected,
            label: '${mail.unread ? 'Unread, ' : ''}$sender, ${mail.subject}',
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
              decoration: BoxDecoration(
                color: widget.isSelected ? colors.surface : (_hovered ? colors.hoverOverlay : null),
                borderRadius: BorderRadius.circular(context.radii.r2xl),
                boxShadow: widget.isSelected ? context.shadows.sm : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Avatar(name: person, color: avatarColor(person), variant: AvatarVariant.solid),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 1,
                      children: [
                        Row(
                          spacing: 6,
                          children: [
                            Expanded(
                              child: JadeText(
                                sender,
                                style: context.text.sm,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            JadeText(
                              RelayData.time(mail.sent),
                              style: context.text.xs.copyWith(
                                color: mail.unread ? colors.foreground : colors.muted,
                              ),
                            ),
                            SizedBox(
                              width: 22,
                              child: mail.unread
                                  ? Center(
                                      child: Surface(
                                        width: 7,
                                        height: 7,
                                        radius: RadiusToken.full,
                                        color: colors.accent.base,
                                      ),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                        JadeText(
                          mail.subject,
                          style: context.text.sm.copyWith(
                            color: mail.unread ? colors.foreground : colors.muted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          spacing: 6,
                          children: [
                            if (mail.attachments.isNotEmpty)
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedAttachment01,
                                size: 13,
                                color: colors.muted,
                              ),
                            Expanded(
                              child: JadeText(
                                mail.preview,
                                style: context.text.sm.copyWith(color: colors.muted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            StarButton(mail: mail, size: 22),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StarButton extends StatelessWidget {
  const StarButton({super.key, required this.mail, this.size = 28});

  final Mail mail;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: mail.starred ? 'Unstar' : 'Star',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => MailStore.instance.toggleStar(mail),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: mail.starred
                  ? StarIcon(size: 16, color: colors.warning.base)
                  : HugeIcon(
                      icon: HugeIcons.strokeRoundedStar,
                      size: 16,
                      color: colors.borderTertiary,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class FolderPicker extends StatelessWidget {
  const FolderPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final store = MailStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Dropdown(
        trigger: Button.ghost(
          onPressed: null,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          trailing: const ChevronDownIcon(),
          child: Text(store.label?.name ?? store.folder.label, style: context.text.h5),
        ),
        items: [
          DropdownSection(
            items: [
              for (final folder in Folder.values)
                DropdownItem(
                  leading: HugeIcon(icon: folderIcons[folder]!, size: 16),
                  label: Text(folder.label),
                  trailing: store.count(folder) > 0 ? Text('${store.count(folder)}') : null,
                  onTap: () => store.openFolder(folder),
                ),
            ],
          ),
          const DropdownSeparator(),
          DropdownSection(
            header: const Text('Labels'),
            items: [
              for (final label in RelayData.labels)
                DropdownItem(
                  leading: LabelDot(label: label, box: 16),
                  label: Text(label.name),
                  onTap: () => store.openLabel(label),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
