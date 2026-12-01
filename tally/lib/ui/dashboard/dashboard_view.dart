import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart' hide AreaChart, Sparkline;

import 'package:tally/app/finance_store.dart';
import 'package:tally/data/tally_data.dart';
import 'package:tally/models/finance_models.dart';
import 'package:tally/ui/dashboard/money_dialogs.dart';
import 'package:tally/ui/shell/tally_shell.dart';
import 'package:tally/ui/transactions/transactions_view.dart';
import 'package:tally/ui/widgets/charts.dart';
import 'package:tally/ui/widgets/page.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  Range _range = Range.month;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    return ListenableBuilder(
      listenable: FinanceStore.instance,
      builder: (context, _) {
        final store = FinanceStore.instance;
        final history = TallyData.history(_range, store.netWorth);
        final change = history.last.value / history.first.value - 1;
        final spent = store.spentThisMonth;
        final earned = store.earnedThisMonth;
        final kpis = [
          ('Net worth', TallyData.money(store.netWorth), 0.0532, false),
          ('Cash', TallyData.money(store.cash), 0.0118, false),
          ('Spent this month', TallyData.money(spent), -0.064, true),
          (
            'Saved this month',
            TallyData.percent(earned == 0 ? 0 : (earned - spent) / earned),
            0.021,
            false,
          ),
        ];
        return FinancePage(
          title: 'Good afternoon, ${TallyData.userName.split(' ').first}',
          actions: [
            Button.secondary(
              size: ButtonSize.sm,
              onPressed: () => showTransfer(context),
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal),
              child: const Text('Move'),
            ),
            Button.primary(
              size: ButtonSize.sm,
              onPressed: () => showSendMoney(context),
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedSent),
              child: const Text('Send'),
            ),
          ],
          children: [
            Grid(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (label, value, delta, goodWhenDown) in kpis)
                  Col(
                    span: 6,
                    lg: 3,
                    child: Panel(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          JadeText(label, style: context.text.xs.copyWith(color: colors.muted)),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              JadeText(value, style: context.text.lg, tabularFigures: true),
                              Delta(value: delta, goodWhenDown: goodWhenDown),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Grid(
              spacing: 12,
              runSpacing: 12,
              children: [
                Col(
                  span: 12,
                  lg: 8,
                  child: Panel(
                    title: 'Net worth',
                    trailing: Tabs(
                      size: SizeToken.sm,
                      variant: TabsVariant.secondary,
                      selectedIndex: _range.index,
                      onChanged: (index) => setState(() => _range = Range.values[index]),
                      tabs: [for (final range in Range.values) Tab(label: Text(range.label))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        JadeText(
                          'All accounts, including investments and credit.',
                          style: context.text.xs.copyWith(color: colors.muted),
                        ),
                        const SizedBox(height: 8),
                        JadeText(
                          TallyData.money(store.netWorth),
                          style: context.text.h4,
                          tabularFigures: true,
                        ),
                        Row(
                          spacing: 6,
                          children: [
                            Delta(value: change),
                            JadeText(
                              'over ${_range.label}',
                              style: context.text.xs.copyWith(color: colors.muted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AreaChart(
                          points: history,
                          height: isMobile ? 200 : 240,
                          showPrevious: false,
                          format: TallyData.compact,
                        ),
                      ],
                    ),
                  ),
                ),
                Col(
                  span: 12,
                  lg: 4,
                  child: Panel(
                    title: 'Accounts',
                    trailing: JadeText(
                      '${store.accounts.length}',
                      style: context.text.xs.copyWith(color: colors.muted),
                    ),
                    child: Column(
                      spacing: 14,
                      children: [
                        for (final account in store.accounts) _AccountRow(account: account),
                        Button.secondary(
                          fullWidth: true,
                          size: ButtonSize.sm,
                          onPressed: () => showTransfer(context),
                          child: const Text('Move money between accounts'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Panel(
              title: 'Recent activity',
              trailing: Button.ghost(
                size: ButtonSize.sm,
                onPressed: () => ShellScope.maybeOf(context)?.selectTab(1),
                trailing: const ChevronRightIcon(),
                child: const Text('All transactions'),
              ),
              child: TransactionList(transactions: store.transactions.take(6).toList()),
            ),
          ],
        );
      },
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final up = account.change >= 0;
    return Row(
      spacing: 10,
      children: [
        Surface(
          variant: SurfaceVariant.secondary,
          radius: RadiusToken.full,
          width: 34,
          height: 34,
          alignment: Alignment.center,
          child: HugeIcon(icon: account.icon, size: 16, color: colors.muted),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              JadeText(account.name, style: context.text.sm),
              JadeText(
                '${account.kind} ${account.number}',
                style: context.text.xs.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 52,
          child: Sparkline(
            values: account.trend,
            color: up ? colors.success.base : colors.danger.base,
            height: 22,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            JadeText(
              TallyData.money(account.balance),
              style: context.text.sm,
              tabularFigures: true,
            ),
            JadeText(
              '${up ? '+' : '−'}${TallyData.percent(account.change)}',
              style: context.text.xs.copyWith(
                color: up ? colors.success.softForeground : colors.danger.softForeground,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
