import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/app/settings.dart';
import 'package:harbor/models/crm_models.dart';

class CrmPage extends StatelessWidget {
  const CrmPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
    this.scrolls = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = context.screenWidth < 1024;
    final isMobile = context.breakpoint.isMobile;
    final gutter = isMobile ? 16.0 : 24.0;

    final heading = Padding(
      padding: EdgeInsets.fromLTRB(gutter, compact ? 4 : 16, gutter, 20),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              if (!compact) JadeText(title, style: context.text.base, weight: FontWeight.w500),
              if (subtitle case final subtitle?)
                JadeText(subtitle, style: context.text.sm.copyWith(color: colors.muted)),
            ],
          ),
          if (actions.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );

    final body = scrolls
        ? ScrollBody(
            padding: EdgeInsets.fromLTRB(0, 0, 0, compact ? 120 : 40),
            children: [
              heading,
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ],
          )
        : null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: compact
          ? AppBar(centerTitle: false, title: Text(title), actions: const [ThemeToggle()])
          : null,
      scrollBody: body,
      body: scrolls
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                Expanded(child: Column(children: children)),
              ],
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

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.all(18),
  });

  final String title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Surface(
      color: context.colors.surface,
      radius: RadiusToken.r2xl,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: JadeText(title, style: context.text.sm, weight: FontWeight.w500),
              ),
              ?trailing,
            ],
          ),
          child,
        ],
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.size = 30});

  final List<List<dynamic>> icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Surface(
      variant: SurfaceVariant.secondary,
      radius: RadiusToken.lg,
      width: size,
      height: size,
      alignment: Alignment.center,
      child: HugeIcon(icon: icon, size: size * 0.53, color: context.colors.muted),
    );
  }
}

class HealthChip extends StatelessWidget {
  const HealthChip({super.key, required this.health});

  final Health health;

  @override
  Widget build(BuildContext context) {
    return Chip(size: SizeToken.sm, color: health.color, label: Text(health.label));
  }
}

class AccountMark extends StatelessWidget {
  const AccountMark({super.key, required this.name, this.size = 32});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    const roles = [
      ColorRoleToken.accent,
      ColorRoleToken.success,
      ColorRoleToken.warning,
      ColorRoleToken.danger,
    ];
    final role = context.colors.role(roles[name.codeUnits.fold(0, (a, b) => a + b) % roles.length]);
    return Surface(
      color: role.soft,
      radius: RadiusToken.lg,
      width: size,
      height: size,
      alignment: Alignment.center,
      child: JadeText(
        name.characters.first,
        style: context.text.sm.copyWith(color: role.softForeground),
      ),
    );
  }
}
