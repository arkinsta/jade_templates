import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:tally/app/settings.dart';
import 'package:tally/models/finance_models.dart';

class FinancePage extends StatelessWidget {
  const FinancePage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = context.screenWidth < 1024;
    final isMobile = context.breakpoint.isMobile;
    final gutter = isMobile ? 16.0 : 24.0;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: compact
          ? AppBar(centerTitle: false, title: Text(title), actions: const [ThemeToggle()])
          : null,
      maxBodyWidth: 1120,
      scrollBody: ScrollBody(
        padding: EdgeInsets.fromLTRB(gutter, compact ? 4 : 20, gutter, compact ? 120 : 40),
        children: [
          if (!compact || actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                spacing: 8,
                children: [
                  if (!compact)
                    Expanded(
                      child: JadeText(title, style: context.text.lg, weight: FontWeight.w500),
                    )
                  else
                    const Spacer(),
                  ...actions,
                ],
              ),
            ),
          ...children,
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
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(18),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Surface(
      color: context.colors.surface,
      radius: RadiusToken.r2xl,
      shadows: context.shadows.sm,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          if (title != null || trailing != null)
            Row(
              spacing: 8,
              children: [
                if (title case final title?)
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

class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, this.size = 32});

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final role = context.colors.role(category.color);
    return Surface(
      color: category.color == ColorRoleToken.default_
          ? context.colors.surfaceSecondary
          : role.soft,
      radius: RadiusToken.full,
      width: size,
      height: size,
      alignment: Alignment.center,
      child: HugeIcon(
        icon: category.icon,
        size: size * 0.5,
        color: category.color == ColorRoleToken.default_
            ? context.colors.muted
            : role.softForeground,
      ),
    );
  }
}

class Delta extends StatelessWidget {
  const Delta({super.key, required this.value, this.label, this.goodWhenDown = false});

  final double value;
  final String? label;
  final bool goodWhenDown;

  @override
  Widget build(BuildContext context) {
    final up = value >= 0;
    final good = up != goodWhenDown;
    return Chip(
      size: SizeToken.sm,
      color: good ? ColorRoleToken.success : ColorRoleToken.danger,
      leading: HugeIcon(
        icon: up ? HugeIcons.strokeRoundedArrowUp02 : HugeIcons.strokeRoundedArrowDown02,
        size: 11,
        color: good ? context.colors.success.softForeground : context.colors.danger.softForeground,
      ),
      label: Text(label ?? '${(value.abs() * 100).toStringAsFixed(2)}%'),
    );
  }
}
