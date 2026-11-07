import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:relay/app/mail_store.dart';
import 'package:relay/ui/compose/compose.dart';
import 'package:relay/ui/mailbox/mail_list.dart';
import 'package:relay/ui/reader/mail_reader.dart';
import 'package:relay/ui/sidebar/mail_sidebar.dart';

class RelayShell extends StatelessWidget {
  const RelayShell({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final width = context.screenWidth;
    final store = MailStore.instance;
    final wide = width >= 1100;

    if (width < 768) return const _MobileMailbox();

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide) const MailSidebar(),
              if (wide) Separator(orientation: OrientationToken.vertical, color: colors.separator),
              SizedBox(
                width: width >= 1280 ? 360 : 320,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!wide)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                        child: Row(
                          children: [
                            const FolderPicker(),
                            const Spacer(),
                            const ThemeToggle(),
                            IconButton(
                              variant: ButtonVariant.ghost,
                              size: ButtonSize.sm,
                              semanticLabel: 'New message',
                              onPressed: () => showCompose(context),
                              icon: const HugeIcon(icon: HugeIcons.strokeRoundedPencilEdit02),
                            ),
                          ],
                        ),
                      ),
                    Expanded(child: MailList(onOpen: store.select)),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                  child: Surface(
                    color: colors.surface,
                    radius: RadiusToken.r3xl,
                    shadows: context.shadows.sm,
                    clipBehavior: Clip.antiAlias,
                    child: switch (store.selected) {
                      final mail? => MailReader(key: ValueKey(mail.id), mail: mail),
                      null => const _NothingOpen(),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NothingOpen extends StatelessWidget {
  const _NothingOpen();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Surface(
              color: colors.surface,
              radius: RadiusToken.xl,
              shadows: context.shadows.md,
              width: 40,
              height: 40,
              alignment: Alignment.center,
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedMailOpen01,
                size: 18,
                color: colors.muted,
              ),
            ),
            const SizedBox(height: 6),
            JadeText('Nothing open', style: context.text.sm, weight: FontWeight.w500),
            JadeText(
              'Pick a conversation from the list to read it here. This is a demo, so nothing you send '
              'or delete is real.',
              style: context.text.xs.copyWith(color: colors.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileMailbox extends StatelessWidget {
  const _MobileMailbox();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppBar(centerTitle: false, title: FolderPicker(), actions: [ThemeToggle()]),
      floatingAction: Padding(
        padding: const EdgeInsets.all(16),
        child: Button.primary(
          size: ButtonSize.lg,
          onPressed: () => showCompose(context),
          leading: const HugeIcon(icon: HugeIcons.strokeRoundedPencilEdit02),
          child: const Text('Compose'),
        ),
      ),
      body: ListenableBuilder(
        listenable: MailStore.instance,
        builder: (context, _) => MailList(
          highlightSelection: false,
          onOpen: (mail) {
            MailStore.instance.select(mail);
            push<void>(
              context: context,
              builder: (_) => MobileReader(id: mail.id),
            );
          },
        ),
      ),
    );
  }
}
