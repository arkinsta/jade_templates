import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:jade_ui/jade_ui.dart' hide AreaChart, ChartLegend, DonutChart;

import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';
import 'package:pulse/ui/widgets/charts.dart';
import 'package:pulse/ui/widgets/page_frame.dart';
import 'package:pulse/ui/widgets/panel.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  DateRange _range = DateRange.quarter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final sessions = PulseData.sessions(_range);
    final total = sessions.fold<double>(0, (sum, point) => sum + point.value);
    final number = NumberFormat.compact();
    final funnelTop = PulseData.funnel.first.value;
    final stats = [
      ('Sessions', number.format(total), 0.092),
      ('Avg. session', '3m 42s', 0.034),
      ('Bounce rate', '38.6%', -0.018),
      ('Pages / session', '4.1', 0.051),
    ];

    return PageFrame(
      title: 'Analytics',
      subtitle: 'Traffic and conversion across every channel.',
      actions: [
        SizedBox(
          width: 190,
          child: Select<DateRange>(
            size: SizeToken.sm,
            value: _range,
            leading: const HugeIcon(icon: HugeIcons.strokeRoundedCalendar03, size: 16),
            items: [
              for (final range in DateRange.values)
                SelectItem(value: range, label: 'Last ${range.label}'),
            ],
            onChanged: (value) => setState(() => _range = value ?? _range),
          ),
        ),
      ],
      children: [
        Panel(
          title: 'Sessions',
          subtitle: 'Last ${_range.label} vs the period before',
          trailing: isMobile
              ? null
              : ChartLegend(
                  items: [('Current', colors.accent.base), ('Previous', colors.borderSecondary)],
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              Grid(
                children: [
                  for (final (label, value, delta) in stats)
                    Col(
                      span: 6,
                      lg: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          JadeText(label, style: context.text.xs.copyWith(color: colors.muted)),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              JadeText(value, style: context.text.h5, tabularFigures: true),
                              DeltaChip(delta: delta),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              AreaChart(
                points: sessions,
                height: isMobile ? 220 : 300,
                format: (value) => number.format(value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Grid(
          children: [
            Col(
              span: 12,
              lg: 7,
              child: Panel(
                title: 'Conversion funnel',
                subtitle:
                    '${PulseData.percent(PulseData.funnel.last.value / funnelTop)} of sessions buy',
                child: Column(
                  spacing: 14,
                  children: [
                    for (final (i, step) in PulseData.funnel.indexed)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 6,
                        children: [
                          Row(
                            children: [
                              Expanded(child: JadeText(step.label, style: context.text.sm)),
                              JadeText(
                                NumberFormat.decimalPattern().format(step.value),
                                style: context.text.sm,
                                tabularFigures: true,
                              ),
                              SizedBox(
                                width: 64,
                                child: JadeText(
                                  i == 0 ? '100%' : PulseData.percent(step.value / funnelTop),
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
                              height: 10,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: ColoredBox(color: colors.surfaceSecondary),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: step.value / funnelTop,
                                    heightFactor: 1,
                                    child: ColoredBox(
                                      color: seriesColors(context, PulseData.funnel.length)[i],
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
            Col(
              span: 12,
              lg: 5,
              child: Panel(
                title: 'Devices',
                subtitle: 'Share of sessions',
                child: Row(
                  spacing: 24,
                  children: [
                    const DonutChart(
                      shares: PulseData.devices,
                      centerLabel: 'Mobile',
                      centerValue: '62%',
                      size: 148,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          for (final (i, device) in PulseData.devices.indexed)
                            Row(
                              spacing: 10,
                              children: [
                                Surface(
                                  width: 8,
                                  height: 8,
                                  radius: RadiusToken.full,
                                  color: seriesColors(context, PulseData.devices.length)[i],
                                ),
                                Expanded(child: JadeText(device.label, style: context.text.sm)),
                                JadeText(
                                  PulseData.percent(device.value),
                                  style: context.text.sm.copyWith(color: colors.muted),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Panel(
          title: 'Top pages',
          subtitle: 'Most visited in the last ${_range.label}',
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: isMobile
              ? Column(
                  children: [
                    for (final (path, views, exit) in PulseData.topPages)
                      ListTile(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        title: Text(path),
                        subtitle: Text('${PulseData.percent(exit)} exit rate'),
                        trailing: JadeText(
                          NumberFormat.compact().format(views),
                          style: context.text.sm,
                          tabularFigures: true,
                        ),
                      ),
                  ],
                )
              : AppTable(
                  cellPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  columns: const [
                    TableColumn(title: Text('Page')),
                    TableColumn(title: Text('Views'), width: 120),
                    TableColumn(title: Text('Exit rate'), width: 200),
                  ],
                  rows: [
                    for (final (path, views, exit) in PulseData.topPages)
                      TableRowData(
                        cells: [
                          JadeText(path, style: context.text.code),
                          JadeText(
                            NumberFormat.decimalPattern().format(views),
                            style: context.text.sm,
                            tabularFigures: true,
                          ),
                          Row(
                            spacing: 10,
                            children: [
                              Expanded(
                                child: ProgressBar(value: exit, size: SizeToken.sm),
                              ),
                              SizedBox(
                                width: 44,
                                child: JadeText(
                                  PulseData.percent(exit),
                                  style: context.text.xs.copyWith(color: colors.muted),
                                  tabularFigures: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
