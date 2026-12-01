import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart' hide AreaChart, BarChart, ChartLegend, DonutChart;

import 'package:pulse/app/orders_store.dart';
import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';
import 'package:pulse/ui/orders/order_details.dart';
import 'package:pulse/ui/shell/pulse_shell.dart';
import 'package:pulse/ui/widgets/charts.dart';
import 'package:pulse/ui/widgets/page_frame.dart';
import 'package:pulse/ui/widgets/panel.dart';

class OverviewView extends StatefulWidget {
  const OverviewView({super.key});

  @override
  State<OverviewView> createState() => _OverviewViewState();
}

class _OverviewViewState extends State<OverviewView> {
  DateRange _range = DateRange.month;
  int _chart = 0;

  String get _greeting {
    final hour = PulseData.today.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final points = PulseData.series(_range);
    final total = points.fold<double>(0, (sum, point) => sum + point.value);
    final previous = points.fold<double>(0, (sum, point) => sum + point.previous);
    final topProducts = [...PulseData.products]..sort((a, b) => b.revenue.compareTo(a.revenue));

    return PageFrame(
      title: '$_greeting, ${PulseData.userName.split(' ').first}',
      subtitle: 'Here’s how ${PulseData.workspace} is doing over the last ${_range.label}.',
      actions: [
        Tabs(
          variant: TabsVariant.secondary,
          size: SizeToken.sm,
          selectedIndex: _range.index,
          onChanged: (index) => setState(() => _range = DateRange.values[index]),
          tabs: [for (final range in DateRange.values) Tab(label: Text(range.short))],
        ),
        if (!isMobile)
          Dropdown(
            placement: PlacementToken.bottomRight,
            trigger: Button.primary(
              size: ButtonSize.sm,
              onPressed: null,
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedDownload04),
              child: const Text('Export'),
            ),
            items: [
              for (final format in ['CSV', 'PDF report', 'Google Sheets'])
                DropdownItem(
                  label: Text('Export as $format'),
                  onTap: () => ToastManager.show(
                    context,
                    title: Text('Preparing your $format export'),
                    description: const Text('We’ll email it to you in a minute.'),
                  ),
                ),
            ],
          ),
      ],
      children: [
        Grid(
          children: [
            for (final metric in PulseData.metrics(_range))
              Col(
                span: 6,
                lg: 3,
                child: MetricCard(metric: metric, caption: 'vs previous ${_range.label}'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Grid(
          children: [
            Col(
              span: 12,
              lg: 8,
              child: Panel(
                title: _chart == 0 ? 'Revenue' : 'Orders',
                subtitle: 'Compared with the previous ${_range.label}',
                trailing: Tabs(
                  size: SizeToken.sm,
                  selectedIndex: _chart,
                  onChanged: (index) => setState(() => _chart = index),
                  tabs: const [
                    Tab(label: Text('Revenue')),
                    Tab(label: Text('Orders')),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      spacing: 10,
                      children: [
                        JadeText(
                          _chart == 0
                              ? PulseData.money(total, cents: false)
                              : '${(total / 72).round()}',
                          style: context.text.h3,
                          tabularFigures: true,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: DeltaChip(delta: total / previous - 1),
                        ),
                        const Spacer(),
                        if (!isMobile)
                          ChartLegend(
                            items: [
                              ('Current', colors.accent.base),
                              ('Previous', colors.borderSecondary),
                            ],
                          ),
                      ],
                    ),
                    if (_chart == 0)
                      AreaChart(
                        points: points,
                        height: isMobile ? 200 : 260,
                        format: PulseData.compactMoney,
                      )
                    else
                      BarChart(
                        points: [
                          for (final point in points)
                            SeriesPoint(point.label, point.value / 72, point.previous / 72),
                        ],
                        height: isMobile ? 200 : 260,
                        showPrevious: true,
                        format: (value) => value.round().toString(),
                      ),
                  ],
                ),
              ),
            ),
            Col(
              span: 12,
              lg: 4,
              child: Panel(
                title: 'Traffic sources',
                subtitle: '48.2k sessions',
                child: Column(
                  spacing: 20,
                  children: [
                    const DonutChart(
                      shares: PulseData.trafficSources,
                      centerLabel: 'Sessions',
                      centerValue: '48.2k',
                    ),
                    Column(
                      spacing: 10,
                      children: [
                        for (final (i, source) in PulseData.trafficSources.indexed)
                          Row(
                            spacing: 10,
                            children: [
                              Surface(
                                width: 8,
                                height: 8,
                                radius: RadiusToken.full,
                                color: seriesColors(context, PulseData.trafficSources.length)[i],
                              ),
                              Expanded(child: JadeText(source.label, style: context.text.sm)),
                              JadeText(
                                PulseData.percent(source.value),
                                style: context.text.sm.copyWith(color: colors.muted),
                                tabularFigures: true,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Grid(
          children: [
            Col(span: 12, lg: 8, child: const _RecentOrders()),
            Col(
              span: 12,
              lg: 4,
              child: Panel(
                title: 'Top products',
                subtitle: 'By revenue',
                child: Column(
                  spacing: 16,
                  children: [
                    for (final product in topProducts.take(5))
                      Row(
                        spacing: 12,
                        children: [
                          Surface(
                            variant: SurfaceVariant.secondary,
                            radius: RadiusToken.lg,
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedPackage,
                              size: 18,
                              color: colors.muted,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                JadeText(
                                  product.name,
                                  style: context.text.sm,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                JadeText(
                                  '${product.sold} sold · ${product.category}',
                                  style: context.text.xs.copyWith(color: colors.muted),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              JadeText(
                                PulseData.compactMoney(product.revenue),
                                style: context.text.sm,
                                tabularFigures: true,
                              ),
                              JadeText(
                                PulseData.percent(product.trend, signed: true),
                                style: context.text.xs.copyWith(
                                  color: product.trend < 0
                                      ? colors.danger.softForeground
                                      : colors.success.softForeground,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RecentOrders extends StatelessWidget {
  const _RecentOrders();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    return ListenableBuilder(
      listenable: OrdersStore.instance,
      builder: (context, _) {
        final orders = OrdersStore.instance.orders.take(6).toList();
        return Panel(
          title: 'Recent orders',
          subtitle: '${OrdersStore.instance.pendingCount} awaiting payment',
          padding: EdgeInsets.fromLTRB(20, 20, 20, isMobile ? 12 : 8),
          trailing: Button.ghost(
            size: ButtonSize.sm,
            onPressed: () => ShellScope.maybeOf(context)?.selectTab(1),
            trailing: const ChevronRightIcon(),
            child: const Text('View all'),
          ),
          child: isMobile
              ? Column(
                  children: [
                    for (final order in orders)
                      ListTile(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        leading: Avatar(name: order.customer.name, size: SizeToken.sm),
                        title: Text(order.customer.name),
                        subtitle: Text('${order.number} · ${PulseData.relative(order.placed)}'),
                        trailing: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            JadeText(
                              PulseData.money(order.total),
                              style: context.text.sm,
                              tabularFigures: true,
                            ),
                            StatusChip(status: order.status),
                          ],
                        ),
                        onTap: () => showOrderDetails(context, order),
                      ),
                  ],
                )
              : AppTable(
                  cellPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  columns: const [
                    TableColumn(title: Text('Order'), width: 84),
                    TableColumn(title: Text('Customer')),
                    TableColumn(title: Text('Status'), width: 120),
                    TableColumn(title: Text('Date'), width: 96),
                    TableColumn(title: Text('Total'), width: 104),
                  ],
                  rows: [
                    for (final order in orders)
                      TableRowData(
                        onTap: () => showOrderDetails(context, order),
                        cells: [
                          JadeText(order.number, style: context.text.sm),
                          Row(
                            spacing: 10,
                            children: [
                              Avatar(name: order.customer.name, size: SizeToken.xs),
                              Flexible(
                                child: JadeText(
                                  order.customer.name,
                                  style: context.text.sm,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: StatusChip(status: order.status),
                          ),
                          JadeText(
                            PulseData.relative(order.placed),
                            style: context.text.sm.copyWith(color: colors.muted),
                          ),
                          JadeText(
                            PulseData.money(order.total),
                            style: context.text.sm,
                            tabularFigures: true,
                          ),
                        ],
                      ),
                  ],
                ),
        );
      },
    );
  }
}
