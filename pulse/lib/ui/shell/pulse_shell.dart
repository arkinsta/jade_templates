import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:pulse/app/orders_store.dart';
import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/ui/analytics/analytics_view.dart';
import 'package:pulse/ui/customers/customers_view.dart';
import 'package:pulse/ui/orders/orders_view.dart';
import 'package:pulse/ui/overview/overview_view.dart';
import 'package:pulse/ui/settings/settings_view.dart';

class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.selectTab, required super.child});

  final ValueChanged<int> selectTab;

  static ShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellScope>();
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => oldWidget.selectTab != selectTab;
}

class _Destination {
  const _Destination(this.label, this.icon, this.builder);

  final String label;
  final List<List<dynamic>> icon;
  final WidgetBuilder builder;
}

class PulseShell extends StatefulWidget {
  const PulseShell({super.key});

  @override
  State<PulseShell> createState() => _PulseShellState();
}

class _PulseShellState extends State<PulseShell> {
  final _controller = TabScaffoldController();

  static final _destinations = [
    _Destination('Overview', HugeIcons.strokeRoundedDashboardSquare02, (_) => const OverviewView()),
    _Destination('Orders', HugeIcons.strokeRoundedShoppingBag02, (_) => const OrdersView()),
    _Destination('Customers', HugeIcons.strokeRoundedUserGroup, (_) => const CustomersView()),
    _Destination('Analytics', HugeIcons.strokeRoundedAnalytics01, (_) => const AnalyticsView()),
    _Destination('Settings', HugeIcons.strokeRoundedSettings02, (_) => const SettingsView()),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _controller.index = index);

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      selectTab: _select,
      child: TabScaffold(
        controller: _controller,
        tabCount: _destinations.length,
        widthBreakpoint: 1024,
        sidebar: _sidebar(context),
        tabBar: BottomTabBar(
          currentIndex: _controller.index,
          onChanged: _select,
          items: [
            for (final destination in _destinations)
              BottomTabBarItem(
                icon: HugeIcon(icon: destination.icon),
                label: destination.label,
              ),
          ],
        ),
        builder: (context, index) => _destinations[index].builder(context),
      ),
    );
  }

  Widget _sidebar(BuildContext context) {
    final colors = context.colors;
    return Sidebar(
      width: 248,
      isBordered: false,
      backgroundColor: colors.background,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        child: Row(
          spacing: 10,
          children: [
            Surface(
              color: colors.accent.base,
              radius: RadiusToken.lg,
              width: 30,
              height: 30,
              alignment: Alignment.center,
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedPulse01,
                size: 18,
                color: colors.accent.foreground,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JadeText('Pulse', style: context.text.sm, weight: FontWeight.w500),
                  JadeText(
                    PulseData.workspace,
                    style: context.text.xs.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: OrdersStore.instance,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          children: [
            for (var i = 0; i < _destinations.length; i++) ...[
              if (i == _destinations.length - 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 6),
                  child: JadeText(
                    'Workspace',
                    style: context.text.xs.copyWith(color: colors.muted),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: ListTile(
                  isSelected: i == _controller.index,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  leading: HugeIcon(
                    icon: _destinations[i].icon,
                    size: 18,
                    color: i == _controller.index ? colors.foreground : colors.muted,
                  ),
                  title: Text(_destinations[i].label),
                  trailing: i == 1 && OrdersStore.instance.pendingCount > 0
                      ? Chip(
                          size: SizeToken.sm,
                          color: ColorRoleToken.accent,
                          label: Text('${OrdersStore.instance.pendingCount}'),
                        )
                      : null,
                  onTap: () => _select(i),
                ),
              ),
            ],
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Surface(
              color: colors.surface,
              radius: RadiusToken.r2xl,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  JadeText('Monthly goal', style: context.text.sm),
                  const ProgressBar(value: 0.72, size: SizeToken.sm),
                  JadeText(
                    '\$86.4k of \$120k this month',
                    style: context.text.xs.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
            User(
              avatarName: PulseData.userName,
              name: const Text(PulseData.userName),
              description: const Text(PulseData.userEmail),
            ),
          ],
        ),
      ),
    );
  }
}
