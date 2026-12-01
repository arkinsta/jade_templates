import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart' hide BarChart, ChartLegend, Sparkline;

import 'package:harbor/app/crm_store.dart';
import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/models/crm_models.dart';
import 'package:harbor/ui/pipeline/deal_details.dart';
import 'package:harbor/ui/shell/harbor_shell.dart';
import 'package:harbor/ui/widgets/charts.dart';
import 'package:harbor/ui/widgets/page.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  DateTimeRange _range = DateTimeRange(
    start: HarborData.today.subtract(const Duration(days: 66)),
    end: HarborData.today,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    return ListenableBuilder(
      listenable: CrmStore.instance,
      builder: (context, _) {
        final store = CrmStore.instance;
        final open = store.open;
        final atRisk = open.where((deal) => deal.health != Health.onTrack).toList();
        final wonCount = store.inStage(Stage.won).length;
        final stages = [
          for (final stage in Stage.values)
            (stage, store.inStage(stage).fold<double>(0, (sum, deal) => sum + deal.amount)),
        ];
        final total = stages.fold<double>(0, (sum, item) => sum + item.$2);
        final topDeals = [...open]..sort((a, b) => b.amount.compareTo(a.amount));
        final byAccount = <String, (Account, double, int)>{};
        for (final deal in open) {
          final current = byAccount[deal.account.name];
          byAccount[deal.account.name] = (
            deal.account,
            (current?.$2 ?? 0) + deal.amount,
            (current?.$3 ?? 0) + 1,
          );
        }
        final topAccounts = byAccount.values.toList()..sort((a, b) => b.$2.compareTo(a.$2));

        final kpis = [
          _Kpi(
            icon: HugeIcons.strokeRoundedMoney03,
            label: 'Pipeline',
            value: HarborData.money(store.pipeline),
            detail: '${open.length} open · ${HarborData.money(store.won)} won',
            delta: '+8%',
            visual: Sparkline(
              values: const [3, 3.4, 3.2, 3.9, 4.1, 4, 4.6, 4.4, 5, 5.3],
              color: colors.accent.base,
              height: 30,
            ),
          ),
          _Kpi(
            icon: HugeIcons.strokeRoundedCalendar03,
            label: 'Meetings today',
            value: '4',
            detail: 'Kestrel · Brightwell',
            visual: Sparkline(
              values: const [2, 3, 2, 5, 3, 4, 6, 3, 4, 4],
              color: colors.accent.base,
              height: 30,
            ),
          ),
          _Kpi(
            icon: HugeIcons.strokeRoundedCancelCircle,
            label: 'Lost this quarter',
            value: '2',
            detail: r'$184K · Pinecrest, Tidewater',
            visual: Sparkline(
              values: const [1, 1, 1.2, 1, 1.4, 1.3, 1.8, 2, 2.4, 2.6],
              color: colors.danger.base,
              height: 30,
            ),
          ),
          _Kpi(
            icon: HugeIcons.strokeRoundedChartIncrease,
            label: 'Win rate',
            value: '${(wonCount / (wonCount + 2) * 100).round()}%',
            detail: '$wonCount won · 2 lost',
            delta: '+4%',
            visual: ProgressBar(value: wonCount / (wonCount + 2), size: SizeToken.sm),
          ),
          _Kpi(
            icon: HugeIcons.strokeRoundedAlert02,
            label: 'At risk',
            value: '${atRisk.length}',
            detail:
                '${HarborData.money(atRisk.fold(0, (sum, deal) => sum + deal.amount))} slipping · ${atRisk.length} of ${open.length} open',
            visual: ProgressBar(
              value: open.isEmpty ? 0 : atRisk.length / open.length,
              size: SizeToken.sm,
              color: ColorRoleToken.warning,
            ),
          ),
          _Kpi(
            icon: HugeIcons.strokeRoundedClock01,
            label: 'Overdue follow-ups',
            value: '${store.overdue}',
            detail: store.overdue == 0 ? 'All caught up' : 'Aldermoor · Pinecrest past due',
            visual: ProgressBar(
              value: store.tasks.isEmpty ? 0 : store.overdue / store.tasks.length,
              size: SizeToken.sm,
              color: ColorRoleToken.danger,
            ),
          ),
        ];

        return CrmPage(
          title: 'Home',
          subtitle: 'Coverage, velocity and follow-through this quarter.',
          actions: [
            SizedBox(
              width: isMobile ? double.infinity : 260,
              child: DateRangePicker(
                value: _range,
                onChanged: (range) {
                  if (range != null) setState(() => _range = range);
                },
              ),
            ),
          ],
          children: [
            Grid(
              spacing: 12,
              runSpacing: 12,
              children: [for (final kpi in kpis) Col(span: 12, sm: 6, xl: 4, child: kpi)],
            ),
            const SizedBox(height: 12),
            Grid(
              spacing: 12,
              runSpacing: 12,
              children: [
                Col(
                  span: 12,
                  lg: 7,
                  child: Panel(
                    title: 'Created vs closed',
                    trailing: ChartLegend(
                      items: [('Created', colors.accent.base), ('Closed', colors.borderSecondary)],
                    ),
                    child: BarChart(
                      height: isMobile ? 200 : 240,
                      showPrevious: true,
                      previousLabel: 'Closed',
                      format: (value) => value.round().toString(),
                      points: [
                        for (final (label, created, closed) in HarborData.createdClosed)
                          SeriesPoint(label, created, closed),
                      ],
                    ),
                  ),
                ),
                Col(
                  span: 12,
                  lg: 5,
                  child: Panel(
                    title: 'Pipeline by stage',
                    trailing: JadeText(
                      HarborData.money(total),
                      style: context.text.sm,
                      tabularFigures: true,
                    ),
                    child: Column(
                      spacing: 12,
                      children: [
                        for (final (i, (stage, amount)) in stages.indexed)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 6,
                            children: [
                              Row(
                                spacing: 8,
                                children: [
                                  Surface(
                                    width: 8,
                                    height: 8,
                                    radius: RadiusToken.full,
                                    color: seriesColors(context, stages.length)[i],
                                  ),
                                  Expanded(child: JadeText(stage.label, style: context.text.sm)),
                                  JadeText(
                                    HarborData.money(amount),
                                    style: context.text.sm,
                                    tabularFigures: true,
                                  ),
                                  SizedBox(
                                    width: 40,
                                    child: JadeText(
                                      total == 0 ? '0%' : '${(amount / total * 100).round()}%',
                                      style: context.text.xs.copyWith(color: colors.muted),
                                      textAlign: TextAlign.end,
                                      tabularFigures: true,
                                    ),
                                  ),
                                ],
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(context.radii.full),
                                child: SizedBox(
                                  height: 6,
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: ColoredBox(color: colors.surfaceSecondary),
                                      ),
                                      FractionallySizedBox(
                                        widthFactor: total == 0 ? 0 : amount / total,
                                        heightFactor: 1,
                                        child: ColoredBox(
                                          color: seriesColors(context, stages.length)[i],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
                  lg: 6,
                  child: Panel(
                    title: 'Top accounts',
                    trailing: Button.ghost(
                      size: ButtonSize.sm,
                      onPressed: () => ShellScope.maybeOf(context)?.selectTab(2),
                      trailing: const ChevronRightIcon(),
                      child: const Text('All accounts'),
                    ),
                    child: Column(
                      spacing: 4,
                      children: [
                        for (final (account, amount, count) in topAccounts.take(5))
                          _Row(
                            leading: AccountMark(name: account.name),
                            title: account.name,
                            subtitle: '$count open · ${account.industry}',
                            value: HarborData.money(amount),
                          ),
                      ],
                    ),
                  ),
                ),
                Col(
                  span: 12,
                  lg: 6,
                  child: Panel(
                    title: 'Biggest opportunities',
                    trailing: Button.ghost(
                      size: ButtonSize.sm,
                      onPressed: () => ShellScope.maybeOf(context)?.selectTab(1),
                      trailing: const ChevronRightIcon(),
                      child: const Text('Pipeline'),
                    ),
                    child: Column(
                      spacing: 4,
                      children: [
                        for (final deal in topDeals.take(5))
                          _Row(
                            leading: AccountMark(name: deal.account.name),
                            title: deal.title,
                            subtitle: '${deal.account.name} · ${deal.owner}',
                            value: HarborData.money(deal.amount),
                            onTap: () => showDealDetails(context, deal.id),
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

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
    required this.visual,
    this.delta,
  });

  final List<List<dynamic>> icon;
  final String label;
  final String value;
  final String detail;
  final Widget visual;
  final String? delta;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Surface(
      color: colors.surface,
      radius: RadiusToken.r2xl,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            spacing: 10,
            children: [
              IconTile(icon: icon, size: 28),
              Expanded(
                child: JadeText(label, style: context.text.sm.copyWith(color: colors.muted)),
              ),
              if (delta case final delta?)
                Chip(size: SizeToken.sm, color: ColorRoleToken.success, label: Text(delta)),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    JadeText(value, style: context.text.h5, tabularFigures: true),
                    JadeText(
                      detail,
                      style: context.text.xs.copyWith(color: colors.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 120, child: visual),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.value,
    this.onTap,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      radius: RadiusToken.xl,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      leading: leading,
      title: Text(title, style: context.text.sm),
      subtitle: Text(subtitle),
      trailing: JadeText(value, style: context.text.sm, tabularFigures: true),
      onTap: onTap,
    );
  }
}
