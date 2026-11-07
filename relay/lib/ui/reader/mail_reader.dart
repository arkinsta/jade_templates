import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:relay/app/mail_store.dart';
import 'package:relay/data/relay_data.dart';
import 'package:relay/models/mail_models.dart';
import 'package:relay/ui/compose/compose.dart';
import 'package:relay/ui/mailbox/mail_list.dart';
import 'package:relay/ui/sidebar/mail_sidebar.dart';

void _moveWithUndo(BuildContext context, Mail mail, Folder folder, String verb) {
  MailStore.instance.move(mail, folder);
  ToastManager.show(
    context,
    title: Text('Conversation $verb'),
    action: Button.ghost(
      size: ButtonSize.sm,
      onPressed: () => MailStore.instance.restore(mail),
      child: const Text('Undo'),
    ),
  );
}

Widget _iconAction(String label, Widget icon, VoidCallback? onPressed) {
  return Tooltip(
    message: label,
    delay: const Duration(milliseconds: 400),
    child: IconButton(
      variant: ButtonVariant.ghost,
      size: ButtonSize.sm,
      semanticLabel: label,
      onPressed: onPressed,
      icon: icon,
    ),
  );
}

List<Widget> _toolbar(BuildContext context, Mail mail, {VoidCallback? after}) {
  return [
    if (mail.folder != Folder.trash)
      _iconAction('Delete', const HugeIcon(icon: HugeIcons.strokeRoundedDelete02), () {
        _moveWithUndo(context, mail, Folder.trash, 'moved to trash');
        after?.call();
      })
    else
      _iconAction('Restore to inbox', const HugeIcon(icon: HugeIcons.strokeRoundedInboxUpload), () {
        _moveWithUndo(context, mail, Folder.inbox, 'restored');
        after?.call();
      }),
    if (mail.folder != Folder.archive)
      _iconAction('Archive', const HugeIcon(icon: HugeIcons.strokeRoundedArchive02), () {
        _moveWithUndo(context, mail, Folder.archive, 'archived');
        after?.call();
      }),
    StarButton(mail: mail, size: 32),
  ];
}

class MailReader extends StatelessWidget {
  const MailReader({super.key, required this.mail});

  final Mail mail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = MailStore.instance;
    final index = store.selectedIndex;
    final total = store.visible.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Row(
            spacing: 2,
            children: [
              CloseButton(onPressed: store.clearSelection),
              const SizedBox(width: 6),
              ..._toolbar(context, mail),
              const Spacer(),
              JadeText(
                '${index + 1} of $total',
                style: context.text.xs.copyWith(color: colors.muted),
                tabularFigures: true,
              ),
              const SizedBox(width: 6),
              _iconAction(
                'Newer',
                const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft02),
                index > 0 ? () => store.step(-1) : null,
              ),
              _iconAction(
                'Older',
                const HugeIcon(icon: HugeIcons.strokeRoundedArrowRight02),
                index < total - 1 ? () => store.step(1) : null,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: MailContent(mail: mail),
          ),
        ),
      ],
    );
  }
}

class MailContent extends StatelessWidget {
  const MailContent({super.key, required this.mail});

  final Mail mail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final recipients = mail.to
        .map((person) => person == RelayData.me ? 'me' : person.name.split(' ').first)
        .join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            JadeText(mail.subject, style: context.text.base, weight: FontWeight.w500),
            for (final label in mail.labels)
              Chip(
                size: SizeToken.sm,
                leading: LabelDot(label: label, box: 10),
                label: Text(label.name),
              ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Avatar(
              name: mail.from.name,
              color: avatarColor(mail.from.name),
              variant: AvatarVariant.solid,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JadeText(mail.from.name, style: context.text.sm),
                  JadeText(mail.from.email, style: context.text.xs.copyWith(color: colors.muted)),
                  Popover(
                    placement: PlacementToken.bottomLeft,
                    padding: const EdgeInsets.all(12),
                    trigger: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        JadeText(
                          'to $recipients',
                          style: context.text.xs.copyWith(color: colors.muted),
                        ),
                        ChevronDownIcon(size: 12, color: colors.muted),
                      ],
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        for (final (label, value) in [
                          ('From', '${mail.from.name} <${mail.from.email}>'),
                          ('To', mail.to.map((person) => person.email).join(', ')),
                          ('Date', RelayData.fullDate(mail.sent)),
                        ])
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 44,
                                child: JadeText(
                                  label,
                                  style: context.text.xs.copyWith(color: colors.muted),
                                ),
                              ),
                              JadeText(value, style: context.text.xs),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 4,
              children: [
                JadeText(
                  RelayData.time(mail.sent),
                  style: context.text.xs.copyWith(color: colors.muted),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _iconAction(
                      'Reply',
                      const HugeIcon(icon: HugeIcons.strokeRoundedMailReply01),
                      () => showCompose(context, replyTo: mail),
                    ),
                    StarButton(mail: mail, size: 32),
                    Dropdown(
                      placement: PlacementToken.bottomRight,
                      trigger: IconButton(
                        variant: ButtonVariant.ghost,
                        size: ButtonSize.sm,
                        semanticLabel: 'More actions',
                        onPressed: null,
                        icon: const HugeIcon(icon: HugeIcons.strokeRoundedMoreVertical),
                      ),
                      items: [
                        DropdownItem(
                          leading: const HugeIcon(
                            icon: HugeIcons.strokeRoundedMailSend02,
                            size: 16,
                          ),
                          label: const Text('Forward'),
                          onTap: () => showCompose(context, forward: mail),
                        ),
                        DropdownItem(
                          leading: const HugeIcon(
                            icon: HugeIcons.strokeRoundedMailOpen01,
                            size: 16,
                          ),
                          label: const Text('Mark as unread'),
                          onTap: () {
                            MailStore.instance.markUnread(mail);
                            MailStore.instance.clearSelection();
                          },
                        ),
                        DropdownItem(
                          leading: const HugeIcon(icon: HugeIcons.strokeRoundedPrinter, size: 16),
                          label: const Text('Print'),
                          onTap: () =>
                              ToastManager.show(context, title: const Text('Preparing to print')),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SelectableText(
            mail.body,
            style: context.text.sm.copyWith(color: colors.foreground, height: 1.7),
          ),
        ),
        if (mail.attachments.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final attachment in mail.attachments)
                SizedBox(
                  width: 232,
                  child: Card(
                    variant: CardVariant.secondary,
                    shadows: const [],
                    isPressable: true,
                    onPressed: () =>
                        ToastManager.show(context, title: Text('Downloading ${attachment.name}')),
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      spacing: 10,
                      children: [
                        Surface(
                          color: colors.surface,
                          radius: RadiusToken.lg,
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedFile02,
                            size: 16,
                            color: colors.muted,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              JadeText(
                                attachment.name,
                                style: context.text.xs,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              JadeText(
                                '${attachment.extension} · ${attachment.size}',
                                style: context.text.xs.copyWith(color: colors.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        Row(
          spacing: 8,
          children: [
            Button.secondary(
              size: ButtonSize.sm,
              onPressed: () => showCompose(context, replyTo: mail),
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedMailReply01),
              child: const Text('Reply'),
            ),
            Button.secondary(
              size: ButtonSize.sm,
              onPressed: () => showCompose(context, forward: mail),
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedMailSend02),
              child: const Text('Forward'),
            ),
          ],
        ),
      ],
    );
  }
}

class MobileReader extends StatelessWidget {
  const MobileReader({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: MailStore.instance,
      builder: (context, _) {
        final mail = MailStore.instance.selected;
        if (mail == null || mail.id != id) {
          return Scaffold(
            appBar: const AppBar(),
            body: EmptyState(
              title: const Text('Message moved'),
              description: const Text('Go back to see the rest of your mail.'),
            ),
          );
        }
        return Scaffold(
          backgroundColor: colors.surface,
          appBar: AppBar(
            actions: _toolbar(context, mail, after: () => Navigator.maybePop(context)),
          ),
          scrollBody: ScrollBody(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [MailContent(mail: mail)],
          ),
        );
      },
    );
  }
}
