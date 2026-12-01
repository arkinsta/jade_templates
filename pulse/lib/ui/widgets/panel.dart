import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart' hide Sparkline;

import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';
import 'package:pulse/ui/widgets/charts.dart';

Color panelColor(BuildContext context) {
  return context.screenWidth < 1024 ? context.colors.surface : context.colors.surfaceSecondary;
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(20),
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Surface(
      color: panelColor(context),
      radius: RadiusToken.r2xl,
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    JadeText(title, style: context.text.base, weight: FontWeight.w500),
                    if (subtitle case final subtitle?)
                      JadeText(subtitle, style: context.text.xs.copyWith(color: colors.muted)),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    return Chip(
      size: SizeToken.sm,
      color: status.color,
      leading: Center(
        child: Surface(
          width: 6,
          height: 6,
          radius: RadiusToken.full,
          color: switch (status.color) {
            ColorRoleToken.success => context.colors.success.base,
            ColorRoleToken.warning => context.colors.warning.base,
            ColorRoleToken.danger => context.colors.danger.base,
            _ => context.colors.accent.base,
          },
        ),
      ),
      label: Text(status.label),
    );
  }
}

class DeltaChip extends StatelessWidget {
  const DeltaChip({super.key, required this.delta});

  final double delta;

  @override
  Widget build(BuildContext context) {
    final up = delta >= 0;
    return Chip(
      size: SizeToken.sm,
      color: up ? ColorRoleToken.success : ColorRoleToken.danger,
      leading: HugeIcon(
        icon: up ? HugeIcons.strokeRoundedArrowUpRight01 : HugeIcons.strokeRoundedArrowDownRight01,
        size: 12,
        color: up ? context.colors.success.softForeground : context.colors.danger.softForeground,
      ),
      label: Text(PulseData.percent(delta)),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.metric, required this.caption});

  final Metric metric;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Surface(
      color: panelColor(context),
      radius: RadiusToken.r2xl,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 8,
            children: [
              HugeIcon(icon: metric.icon, size: 16, color: colors.muted),
              Expanded(
                child: JadeText(
                  metric.label,
                  style: context.text.sm.copyWith(color: colors.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              JadeText(metric.value, style: context.text.h4, tabularFigures: true),
              DeltaChip(delta: metric.delta),
            ],
          ),
          const SizedBox(height: 4),
          JadeText(caption, style: context.text.xs.copyWith(color: colors.muted)),
          const SizedBox(height: 12),
          Sparkline(
            values: metric.series,
            color: metric.delta >= 0 ? colors.accent.base : colors.danger.base,
            height: 32,
          ),
        ],
      ),
    );
  }
}
