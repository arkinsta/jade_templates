import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:pulse/app/settings.dart';
import 'package:pulse/data/pulse_data.dart';

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final compact = context.screenWidth < 1024;

    if (compact) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          centerTitle: false,
          title: Text(title),
          actions: [const _ThemeToggle(), const _Notifications()],
        ),
        scrollBody: ScrollBody(
          padding: EdgeInsets.fromLTRB(isMobile ? 16 : 24, 8, isMobile ? 16 : 24, 120),
          children: [
            if (subtitle != null || actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    if (subtitle case final subtitle?)
                      JadeText(subtitle, style: context.text.sm.copyWith(color: colors.muted)),
                    if (actions.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, children: actions),
                  ],
                ),
              ),
            ...children,
          ],
        ),
      );
    }

    return ColoredBox(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
        child: Surface(
          color: colors.surface,
          radius: RadiusToken.r3xl,
          shadows: context.shadows.sm,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const Padding(padding: EdgeInsets.symmetric(horizontal: 32), child: _TopBar()),
              Expanded(child: _desktopBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _desktopBody(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.surface,
      scrollBody: ScrollBody(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 48),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 28),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 16,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      JadeText(title, style: context.text.h4),
                      if (subtitle case final subtitle?)
                        JadeText(subtitle, style: context.text.sm.copyWith(color: colors.muted)),
                    ],
                  ),
                ),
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

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 64,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.separator)),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Input(
                  readOnly: true,
                  size: SizeToken.sm,
                  variant: FieldVariant.secondary,
                  placeholder: 'Search orders, customers…',
                  prefix: const SearchIcon(),
                  suffix: const Kbd(keys: ['⌘', 'K']),
                  onTap: () => _openSearch(context),
                ),
              ),
            ),
          ),
          const _ThemeToggle(),
          const _Notifications(),
        ],
      ),
    );
  }

  void _openSearch(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        title: const Text('Search'),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const SearchField(autofocus: true, placeholder: 'Search orders, customers…'),
            for (final order in PulseData.orders.take(4))
              ListTile(
                leading: Avatar(name: order.customer.name, size: SizeToken.sm),
                title: Text('${order.number} · ${order.customer.name}'),
                subtitle: Text(PulseData.money(order.total)),
                onTap: () => Navigator.pop(context),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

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

class _Notifications extends StatelessWidget {
  const _Notifications();

  static const _items = [
    ('New order #4821 from Amara Okafor', '18m ago', HugeIcons.strokeRoundedShoppingBag02),
    ('Stoneware Mug Set is low on stock', '2h ago', HugeIcons.strokeRoundedPackage),
    ('Leather Card Holder sold out', '5h ago', HugeIcons.strokeRoundedAlert02),
    ('Weekly report is ready', '1d ago', HugeIcons.strokeRoundedFile02),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Popover(
      placement: PlacementToken.bottomRight,
      padding: const EdgeInsets.all(8),
      maxWidth: 340,
      trigger: Badge(
        isDot: true,
        color: ColorRoleToken.danger,
        child: IconButton(
          variant: ButtonVariant.ghost,
          size: ButtonSize.sm,
          semanticLabel: 'Notifications',
          onPressed: null,
          icon: const HugeIcon(icon: HugeIcons.strokeRoundedNotification02),
        ),
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
              child: JadeText('Notifications', style: context.text.sm, weight: FontWeight.w500),
            ),
            for (final (title, time, icon) in _items)
              ListTile(
                leading: Surface(
                  variant: SurfaceVariant.secondary,
                  radius: RadiusToken.lg,
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  child: HugeIcon(icon: icon, size: 16, color: colors.muted),
                ),
                title: Text(title),
                subtitle: Text(time),
              ),
          ],
        ),
      ),
    );
  }
}
