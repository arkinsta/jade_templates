import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:relay/app/mail_store.dart';
import 'package:relay/app/settings.dart';
import 'package:relay/data/relay_data.dart';
import 'package:relay/models/mail_models.dart';
import 'package:relay/ui/compose/compose.dart';

const folderIcons = {
  Folder.inbox: HugeIcons.strokeRoundedInbox,
  Folder.starred: HugeIcons.strokeRoundedStar,
  Folder.sent: HugeIcons.strokeRoundedSent,
  Folder.drafts: HugeIcons.strokeRoundedFile02,
  Folder.archive: HugeIcons.strokeRoundedArchive02,
  Folder.trash: HugeIcons.strokeRoundedDelete02,
};

Color labelColor(BuildContext context, MailLabel label) => context.colors.role(label.color).base;

ColorRoleToken avatarColor(String name) {
  const roles = [
    ColorRoleToken.accent,
    ColorRoleToken.success,
    ColorRoleToken.warning,
    ColorRoleToken.danger,
    ColorRoleToken.default_,
  ];
  return roles[name.codeUnits.fold(0, (sum, unit) => sum + unit) % roles.length];
}

class LabelDot extends StatelessWidget {
  const LabelDot({super.key, required this.label, this.box = 18});

  final MailLabel label;
  final double box;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: box,
      child: Center(
        child: Surface(
          width: 8,
          height: 8,
          radius: RadiusToken.full,
          color: labelColor(context, label),
        ),
      ),
    );
  }
}

class MailSidebar extends StatelessWidget {
  const MailSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = MailStore.instance;
    return Sidebar(
      width: 256,
      isBordered: false,
      backgroundColor: colors.background,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 10, 12),
        child: Row(
          spacing: 4,
          children: [
            Expanded(
              child: User(
                avatarName: RelayData.me.name,
                size: SizeToken.sm,
                name: Text(RelayData.me.name),
                description: Text(RelayData.me.email),
              ),
            ),
            const ThemeToggle(),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            for (final folder in Folder.values)
              _NavRow(
                isSelected: store.label == null && store.folder == folder,
                leading: HugeIcon(icon: folderIcons[folder]!, size: 18, color: colors.foreground),
                label: folder.label,
                count: store.count(folder),
                onTap: () => store.openFolder(folder),
              ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: Separator(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: JadeText('Labels', style: context.text.xs.copyWith(color: colors.muted)),
            ),
            for (final label in RelayData.labels)
              _NavRow(
                isSelected: store.label == label,
                leading: LabelDot(label: label),
                label: label.name,
                onTap: () => store.openLabel(label),
              ),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.all(12),
        child: Button.primary(
          fullWidth: true,
          size: ButtonSize.sm,
          onPressed: () => showCompose(context),
          leading: const HugeIcon(icon: HugeIcons.strokeRoundedPencilEdit02),
          child: const Text('New message'),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.isSelected,
    required this.leading,
    required this.label,
    required this.onTap,
    this.count = 0,
  });

  final bool isSelected;
  final Widget leading;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        isSelected: isSelected,
        radius: RadiusToken.xl,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        leading: leading,
        title: Text(label, style: context.text.sm),
        trailing: count > 0
            ? JadeText('$count', style: context.text.xs, tabularFigures: true)
            : null,
        onTap: onTap,
      ),
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return IconButton(
      variant: ButtonVariant.ghost,
      size: ButtonSize.sm,
      semanticLabel: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => Settings.instance.toggleBrightness(context.theme.brightness),
      icon: HugeIcon(icon: isDark ? HugeIcons.strokeRoundedSun03 : HugeIcons.strokeRoundedMoon02),
    );
  }
}
