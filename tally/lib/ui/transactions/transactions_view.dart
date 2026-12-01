import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:tally/app/finance_store.dart';
import 'package:tally/data/tally_data.dart';
import 'package:tally/models/finance_models.dart';
import 'package:tally/ui/widgets/page.dart';

class TransactionsView extends StatefulWidget {
  const TransactionsView({super.key});

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  static const _pageSize = 12;

  String _query = '';
  Category? _category;
  int _type = 0;
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    return ListenableBuilder(
      listenable: FinanceStore.instance,
      builder: (context, _) {
        final query = _query.trim().toLowerCase();
        final filtered = FinanceStore.instance.transactions.where((txn) {
          if (_category != null && txn.category != _category) return false;
          if (_type == 1 && txn.amount < 0) return false;
          if (_type == 2 && txn.amount > 0) return false;
          return query.isEmpty || txn.merchant.toLowerCase().contains(query);
        }).toList();
        final pages = (filtered.length / _pageSize).ceil().clamp(1, 999);
        final page = _page.clamp(1, pages);
        final visible = filtered.skip((page - 1) * _pageSize).take(_pageSize).toList();
        final inflow = filtered
            .where((txn) => txn.amount > 0)
            .fold<double>(0, (s, t) => s + t.amount);
        final outflow = filtered
            .where((txn) => txn.amount < 0)
            .fold<double>(0, (s, t) => s - t.amount);

        return FinancePage(
          title: 'Transactions',
          children: [
            Grid(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (label, value, color) in [
                  ('Money in', TallyData.money(inflow), colors.success.softForeground),
                  ('Money out', TallyData.money(outflow), colors.foreground),
                  ('Net', TallyData.money(inflow - outflow, signed: true), colors.foreground),
                ])
                  Col(
                    span: 12,
                    sm: 4,
                    child: Panel(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          JadeText(label, style: context.text.xs.copyWith(color: colors.muted)),
                          JadeText(
                            value,
                            style: context.text.lg.copyWith(color: color),
                            tabularFigures: true,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 260,
                  child: SearchField(
                    size: SizeToken.sm,
                    placeholder: 'Search merchants',
                    onQueryChanged: (value) => setState(() {
                      _query = value;
                      _page = 1;
                    }),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 190,
                  child: Select<String>(
                    size: SizeToken.sm,
                    value: _category?.name ?? 'all',
                    items: [
                      const SelectItem(value: 'all', label: 'All categories'),
                      for (final category in Category.values)
                        SelectItem(value: category.name, label: category.label),
                    ],
                    onChanged: (value) => setState(() {
                      _category = Category.values.where((c) => c.name == value).firstOrNull;
                      _page = 1;
                    }),
                  ),
                ),
                Tabs(
                  size: SizeToken.sm,
                  selectedIndex: _type,
                  onChanged: (index) => setState(() {
                    _type = index;
                    _page = 1;
                  }),
                  tabs: const [
                    Tab(label: Text('All')),
                    Tab(label: Text('In')),
                    Tab(label: Text('Out')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              EmptyState(
                leading: HugeIcon(
                  icon: HugeIcons.strokeRoundedSearchRemove,
                  size: 28,
                  color: colors.muted,
                ),
                title: const Text('No transactions found'),
                description: const Text('Try another search or category.'),
              )
            else ...[
              Panel(
                padding: const EdgeInsets.all(8),
                child: TransactionList(transactions: visible),
              ),
              const SizedBox(height: 14),
              Pagination(
                total: pages,
                page: page,
                onChanged: (value) => setState(() => _page = value),
                summary: Text(
                  '${(page - 1) * _pageSize + 1}–${(page - 1) * _pageSize + visible.length} of ${filtered.length}',
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class TransactionList extends StatelessWidget {
  const TransactionList({super.key, required this.transactions});

  final List<Txn> transactions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = FinanceStore.instance;
    Widget amount(Txn txn) => JadeText(
      TallyData.money(txn.amount, signed: txn.amount > 0),
      style: context.text.sm.copyWith(color: txn.amount > 0 ? colors.success.softForeground : null),
      tabularFigures: true,
    );

    if (context.breakpoint.isMobile) {
      return Column(
        children: [
          for (final txn in transactions)
            ListTile(
              radius: RadiusToken.xl,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              leading: CategoryIcon(category: txn.category),
              title: Text(txn.merchant),
              subtitle: Text('${txn.category.label} · ${TallyData.date(txn.date)}'),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  amount(txn),
                  if (txn.pending)
                    JadeText(
                      'Pending',
                      style: context.text.xs.copyWith(color: colors.warning.softForeground),
                    ),
                ],
              ),
              onTap: () => _showTxn(context, txn),
            ),
        ],
      );
    }

    return AppTable(
      cellPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      columns: const [
        TableColumn(title: Text('Merchant')),
        TableColumn(title: Text('Category'), width: 170),
        TableColumn(title: Text('Account'), width: 150),
        TableColumn(title: Text('Date'), width: 120),
        TableColumn(title: Text('Amount'), width: 130),
      ],
      rows: [
        for (final txn in transactions)
          TableRowData(
            onTap: () => _showTxn(context, txn),
            cells: [
              Row(
                spacing: 10,
                children: [
                  CategoryIcon(category: txn.category, size: 28),
                  Flexible(child: JadeText(txn.merchant, style: context.text.sm, maxLines: 1)),
                  if (txn.pending)
                    Chip(
                      size: SizeToken.sm,
                      color: ColorRoleToken.warning,
                      label: const Text('Pending'),
                    ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(size: SizeToken.sm, label: Text(txn.category.label)),
              ),
              JadeText(
                store.account(txn.accountId).name,
                style: context.text.sm.copyWith(color: colors.muted),
              ),
              JadeText(
                TallyData.date(txn.date),
                style: context.text.sm.copyWith(color: colors.muted),
              ),
              amount(txn),
            ],
          ),
      ],
    );
  }

  Future<void> _showTxn(BuildContext context, Txn txn) {
    return showDialog<void>(
      context: context,
      builder: (dialog) {
        final colors = dialog.colors;
        final rows = [
          ('Status', txn.pending ? 'Pending' : 'Completed'),
          ('Category', txn.category.label),
          ('Account', FinanceStore.instance.account(txn.accountId).name),
          ('Date', TallyData.dateTime(txn.date)),
          ('Reference', txn.id.toUpperCase()),
        ];
        return Dialog(
          title: Text(txn.merchant),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Center(child: CategoryIcon(category: txn.category, size: 48)),
              Center(
                child: JadeText(
                  TallyData.money(txn.amount, signed: true),
                  style: dialog.text.h4.copyWith(
                    color: txn.amount > 0 ? colors.success.softForeground : null,
                  ),
                  tabularFigures: true,
                ),
              ),
              const SizedBox(height: 4),
              for (final (label, value) in rows)
                Row(
                  children: [
                    Expanded(
                      child: JadeText(label, style: dialog.text.sm.copyWith(color: colors.muted)),
                    ),
                    JadeText(value, style: dialog.text.sm),
                  ],
                ),
            ],
          ),
          footer: DialogActions(
            children: [
              Button.secondary(
                onPressed: () {
                  Navigator.pop(dialog);
                  ToastManager.show(context, title: const Text('Thanks, we’ll look into it'));
                },
                child: const Text('Report a problem'),
              ),
              Button.primary(onPressed: () => Navigator.pop(dialog), child: const Text('Done')),
            ],
          ),
        );
      },
    );
  }
}
