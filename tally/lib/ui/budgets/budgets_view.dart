import 'package:jade_ui/jade_ui.dart' hide DonutChart;

import 'package:tally/app/finance_store.dart';
import 'package:tally/data/tally_data.dart';
import 'package:tally/models/finance_models.dart';
import 'package:tally/ui/widgets/charts.dart';
import 'package:tally/ui/widgets/page.dart';

class BudgetsView extends StatefulWidget {
  const BudgetsView({super.key});

  @override
  State<BudgetsView> createState() => _BudgetsViewState();
}

class _BudgetsViewState extends State<BudgetsView> {
  final Map<Category, double> _limits = {
    for (final budget in TallyData.budgets) budget.category: budget.limit,
  };

  Future<void> _edit(Category category) async {
    var value = _limits[category]!;
    final max = (value * 2).clamp(200, 4000).toDouble();
    final saved = await showDialog<double>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setDialogState) => Dialog(
          title: Text('${category.label} budget'),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              JadeText(
                '${TallyData.money(value, cents: false)} a month',
                style: dialog.text.h4,
                tabularFigures: true,
              ),
              Slider(
                value: value,
                min: 0,
                max: max,
                step: 10,
                onChanged: (next) => setDialogState(() => value = next),
              ),
            ],
          ),
          footer: DialogActions(
            children: [
              Button.ghost(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
              Button.primary(
                onPressed: () => Navigator.pop(dialog, value),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    if (saved == null || !mounted) return;
    setState(() => _limits[category] = saved);
    ToastManager.show(context, title: Text('${category.label} budget updated'));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: FinanceStore.instance,
      builder: (context, _) {
        final store = FinanceStore.instance;
        final spent = {for (final category in _limits.keys) category: store.spentIn(category)};
        final totalSpent = spent.values.fold<double>(0, (sum, value) => sum + value);
        final totalLimit = _limits.values.fold<double>(0, (sum, value) => sum + value);
        final shares = [
          for (final entry in spent.entries)
            if (entry.value > 0) Share(entry.key.label, entry.value / totalSpent),
        ];
        return FinancePage(
          title: 'Budgets',
          children: [
            Grid(
              spacing: 12,
              runSpacing: 12,
              children: [
                Col(
                  span: 12,
                  lg: 5,
                  child: Panel(
                    title: 'Last 30 days',
                    child: Column(
                      spacing: 18,
                      children: [
                        DonutChart(
                          shares: shares,
                          centerLabel: 'of ${TallyData.money(totalLimit, cents: false)}',
                          centerValue: TallyData.money(totalSpent, cents: false),
                        ),
                        ProgressBar(
                          value: totalLimit == 0 ? 0 : (totalSpent / totalLimit).clamp(0, 1),
                          label: const Text('Overall'),
                          valueLabel: Text('${(totalSpent / totalLimit * 100).round()}%'),
                        ),
                        JadeText(
                          totalSpent <= totalLimit
                              ? '${TallyData.money(totalLimit - totalSpent)} left across all budgets.'
                              : '${TallyData.money(totalSpent - totalLimit)} over budget.',
                          style: context.text.sm.copyWith(color: colors.muted),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                Col(
                  span: 12,
                  lg: 7,
                  child: Panel(
                    title: 'By category',
                    child: Column(
                      spacing: 6,
                      children: [
                        for (final entry in _limits.entries)
                          _BudgetRow(
                            category: entry.key,
                            limit: entry.value,
                            spent: spent[entry.key] ?? 0,
                            onEdit: () => _edit(entry.key),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.category,
    required this.limit,
    required this.spent,
    required this.onEdit,
  });

  final Category category;
  final double limit;
  final double spent;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ratio = limit == 0 ? 1.0 : spent / limit;
    final over = spent > limit;
    return ListTile(
      radius: RadiusToken.xl,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      onTap: onEdit,
      leading: CategoryIcon(category: category, size: 36),
      title: Row(
        children: [
          Expanded(child: Text(category.label)),
          JadeText(
            '${TallyData.money(spent, cents: false)} / ${TallyData.money(limit, cents: false)}',
            style: context.text.sm.copyWith(
              color: over ? colors.danger.softForeground : colors.muted,
            ),
            tabularFigures: true,
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ProgressBar(
          value: ratio.clamp(0, 1),
          size: SizeToken.sm,
          color: over
              ? ColorRoleToken.danger
              : (ratio > 0.85 ? ColorRoleToken.warning : ColorRoleToken.accent),
        ),
      ),
    );
  }
}
