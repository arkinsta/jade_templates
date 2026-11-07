import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:tally/data/tally_data.dart';
import 'package:tally/ui/budgets/budgets_view.dart';
import 'package:tally/ui/cards/cards_view.dart';
import 'package:tally/ui/dashboard/dashboard_view.dart';
import 'package:tally/ui/transactions/transactions_view.dart';
import 'package:tally/ui/widgets/page.dart';

class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.selectTab, required super.child});

  final ValueChanged<int> selectTab;

  static ShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellScope>();
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => oldWidget.selectTab != selectTab;
}

class TallyShell extends StatefulWidget {
  const TallyShell({super.key});

  @override
  State<TallyShell> createState() => _TallyShellState();
}

class _TallyShellState extends State<TallyShell> {
  final _controller = TabScaffoldController();

  static final _destinations = <(String, List<List<dynamic>>, WidgetBuilder)>[
    ('Dashboard', HugeIcons.strokeRoundedHome01, (_) => const DashboardView()),
    ('Transactions', HugeIcons.strokeRoundedTransactionHistory, (_) => const TransactionsView()),
    ('Budgets', HugeIcons.strokeRoundedPieChart, (_) => const BudgetsView()),
    ('Cards', HugeIcons.strokeRoundedCreditCard, (_) => const CardsView()),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _controller.index = index);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ShellScope(
      selectTab: _select,
      child: TabScaffold(
        controller: _controller,
        tabCount: _destinations.length,
        widthBreakpoint: 1024,
        sidebar: Sidebar(
          width: 232,
          backgroundColor: colors.background,
          header: const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: User(
                    avatarName: TallyData.userName,
                    size: SizeToken.sm,
                    name: Text(TallyData.userName),
                    description: Text(TallyData.userEmail),
                  ),
                ),
                ThemeToggle(),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final (i, (label, icon, _)) in _destinations.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: ListTile(
                    isSelected: i == _controller.index,
                    radius: RadiusToken.xl,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    leading: HugeIcon(
                      icon: icon,
                      size: 17,
                      color: i == _controller.index ? colors.foreground : colors.muted,
                    ),
                    title: Text(label, style: context.text.sm),
                    onTap: () => _select(i),
                  ),
                ),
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
                spacing: 6,
                children: [
                  JadeText('Savings goal', style: context.text.sm),
                  JadeText(
                    'Kitchen renovation · \$18.4k of \$25k',
                    style: context.text.xs.copyWith(color: colors.muted),
                  ),
                  const SizedBox(height: 2),
                  const ProgressBar(value: 0.74, size: SizeToken.sm),
                ],
              ),
            ),
          ),
        ),
        tabBar: BottomTabBar(
          currentIndex: _controller.index,
          onChanged: _select,
          items: [
            for (final (label, icon, _) in _destinations)
              BottomTabBarItem(
                icon: HugeIcon(icon: icon),
                label: label,
              ),
          ],
        ),
        builder: (context, index) => _destinations[index].$3(context),
      ),
    );
  }
}
