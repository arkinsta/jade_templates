import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/models/crm_models.dart';

List<Color> seriesColors(BuildContext context, int count) {
  final base = context.colors.accent.base;
  final tint = context.isDark ? context.colors.foreground : context.colors.surface;
  return [
    for (var i = 0; i < count; i++) Color.lerp(base, tint, count < 2 ? 0 : i / (count - 1) * 0.72)!,
  ];
}

class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.items});

  final List<(String, Color)> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final (label, color) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Surface(width: 8, height: 8, radius: RadiusToken.full, color: color),
              JadeText(label, style: context.text.xs.copyWith(color: context.colors.muted)),
            ],
          ),
      ],
    );
  }
}

class _ChartFrame extends StatefulWidget {
  const _ChartFrame({
    required this.points,
    required this.height,
    required this.format,
    required this.painter,
    required this.showPrevious,
    required this.previousLabel,
  });

  final List<SeriesPoint> points;
  final double height;
  final String Function(double value) format;
  final CustomPainter Function(int? hovered, _ChartStyle style) painter;
  final bool showPrevious;
  final String previousLabel;

  @override
  State<_ChartFrame> createState() => _ChartFrameState();
}

class _ChartFrameState extends State<_ChartFrame> {
  int? _hovered;

  void _update(Offset position, double width) {
    final plot = width - _ChartStyle.leftGutter;
    final count = widget.points.length;
    if (count == 0 || plot <= 0) return;
    final x = (position.dx - _ChartStyle.leftGutter).clamp(0.0, plot);
    final index = (x / plot * count).floor().clamp(0, count - 1);
    if (index != _hovered) setState(() => _hovered = index);
  }

  void _clear() {
    if (_hovered != null) setState(() => _hovered = null);
  }

  @override
  Widget build(BuildContext context) {
    final style = _ChartStyle.of(context, widget.format);
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final hovered = _hovered;
          return MouseRegion(
            onHover: (event) => _update(event.localPosition, width),
            onExit: (_) => _clear(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _update(details.localPosition, width),
              onHorizontalDragUpdate: (details) => _update(details.localPosition, width),
              onHorizontalDragEnd: (_) => _clear(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: widget.painter(hovered, style)),
                    ),
                  ),
                  if (hovered != null)
                    _Tooltip(
                      point: widget.points[hovered],
                      index: hovered,
                      count: widget.points.length,
                      width: width,
                      format: widget.format,
                      showPrevious: widget.showPrevious,
                      previousLabel: widget.previousLabel,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({
    required this.point,
    required this.index,
    required this.count,
    required this.width,
    required this.format,
    required this.showPrevious,
    required this.previousLabel,
  });

  final SeriesPoint point;
  final int index;
  final int count;
  final double width;
  final String Function(double value) format;
  final bool showPrevious;
  final String previousLabel;

  static const _width = 156.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final plot = width - _ChartStyle.leftGutter;
    final center = _ChartStyle.leftGutter + plot / count * (index + 0.5);
    final left = (center + 12 + _width > width) ? center - 12 - _width : center + 12;
    final change = point.previous == 0 ? 0.0 : point.value / point.previous - 1;
    return Positioned(
      left: left.clamp(0.0, math.max(0.0, width - _width)),
      top: 0,
      width: _width,
      child: IgnorePointer(
        child: Surface(
          color: colors.overlay,
          radius: RadiusToken.xl,
          shadows: context.shadows.overlay,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              JadeText(point.label, style: context.text.xs.copyWith(color: colors.muted)),
              JadeText(
                format(point.value),
                style: context.text.sm.copyWith(color: colors.overlayForeground),
                tabularFigures: true,
              ),
              if (showPrevious)
                Row(
                  spacing: 6,
                  children: [
                    Expanded(
                      child: JadeText(
                        '$previousLabel ${format(point.previous)}',
                        style: context.text.xs.copyWith(color: colors.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    JadeText(
                      '${change < 0 ? '−' : '+'}${(change.abs() * 100).toStringAsFixed(0)}%',
                      style: context.text.xs.copyWith(
                        color: change < 0
                            ? colors.danger.softForeground
                            : colors.success.softForeground,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartStyle {
  const _ChartStyle({
    required this.accent,
    required this.previous,
    required this.grid,
    required this.label,
    required this.surface,
    required this.format,
  });

  factory _ChartStyle.of(BuildContext context, String Function(double value) format) {
    final colors = context.colors;
    return _ChartStyle(
      accent: colors.accent.base,
      previous: colors.borderSecondary,
      grid: colors.separator,
      label: context.text.xs.copyWith(color: colors.muted),
      surface: colors.surface,
      format: format,
    );
  }

  static const leftGutter = 52.0;
  static const bottomGutter = 26.0;
  static const topGutter = 8.0;

  final Color accent;
  final Color previous;
  final Color grid;
  final TextStyle label;
  final Color surface;
  final String Function(double value) format;

  bool equals(_ChartStyle other) {
    return accent == other.accent &&
        previous == other.previous &&
        grid == other.grid &&
        label == other.label &&
        surface == other.surface;
  }
}

double _niceMax(double value) {
  if (value <= 0) return 1;
  final raw = value / 4;
  final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final step in [1.0, 2.0, 2.5, 5.0, 10.0]) {
    if (step * magnitude >= raw) return step * magnitude * 4;
  }
  return 40 * magnitude;
}

void _paintAxes(Canvas canvas, Size size, _ChartStyle style, List<SeriesPoint> points, double max) {
  final plotHeight = size.height - _ChartStyle.bottomGutter - _ChartStyle.topGutter;
  final plotWidth = size.width - _ChartStyle.leftGutter;
  final grid = Paint()
    ..color = style.grid
    ..strokeWidth = 1;
  const lines = 4;
  for (var i = 0; i <= lines; i++) {
    final y = _ChartStyle.topGutter + plotHeight - plotHeight * i / lines;
    final dash = i == 0 ? plotWidth : 4.0;
    for (var x = _ChartStyle.leftGutter; x < size.width; x += dash + (i == 0 ? 0 : 4)) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + dash, size.width), y), grid);
    }
    final painter = TextPainter(
      text: TextSpan(text: style.format(max * i / lines), style: style.label),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: _ChartStyle.leftGutter - 8);
    painter.paint(canvas, Offset(0, y - painter.height / 2));
  }
  final count = points.length;
  final step = math.max(1, (count / math.max(1, plotWidth / 64)).ceil());
  for (var i = 0; i < count; i += step) {
    final painter = TextPainter(
      text: TextSpan(text: points[i].label, style: style.label),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    final x = _ChartStyle.leftGutter + plotWidth / count * (i + 0.5) - painter.width / 2;
    painter.paint(canvas, Offset(x, size.height - painter.height));
  }
}

class AreaChart extends StatelessWidget {
  const AreaChart({
    super.key,
    required this.points,
    required this.format,
    this.height = 260,
    this.showPrevious = true,
    this.previousLabel = 'Previous',
  });

  final List<SeriesPoint> points;
  final String Function(double value) format;
  final double height;
  final bool showPrevious;
  final String previousLabel;

  @override
  Widget build(BuildContext context) {
    return _ChartFrame(
      points: points,
      height: height,
      format: format,
      showPrevious: showPrevious,
      previousLabel: previousLabel,
      painter: (hovered, style) => _AreaPainter(points, hovered, style, showPrevious),
    );
  }
}

class _AreaPainter extends CustomPainter {
  _AreaPainter(this.points, this.hovered, this.style, this.showPrevious);

  final List<SeriesPoint> points;
  final int? hovered;
  final _ChartStyle style;
  final bool showPrevious;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final peak = points.fold<double>(
      0,
      (max, point) => math.max(max, math.max(point.value, showPrevious ? point.previous : 0)),
    );
    final max = _niceMax(peak * 1.05);
    _paintAxes(canvas, size, style, points, max);

    final plotHeight = size.height - _ChartStyle.bottomGutter - _ChartStyle.topGutter;
    final plotWidth = size.width - _ChartStyle.leftGutter;
    final step = plotWidth / points.length;
    Offset at(int i, double value) => Offset(
      _ChartStyle.leftGutter + step * (i + 0.5),
      _ChartStyle.topGutter + plotHeight - plotHeight * value / max,
    );

    Path smooth(List<Offset> offsets) {
      final path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        final a = offsets[i - 1];
        final b = offsets[i];
        final mid = (a.dx + b.dx) / 2;
        path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
      }
      return path;
    }

    if (showPrevious) {
      final previous = smooth([for (var i = 0; i < points.length; i++) at(i, points[i].previous)]);
      final dashed = Path();
      for (final metric in previous.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 9) {
          dashed.addPath(metric.extractPath(d, math.min(d + 5, metric.length)), Offset.zero);
        }
      }
      canvas.drawPath(
        dashed,
        Paint()
          ..color = style.previous
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    final offsets = [for (var i = 0; i < points.length; i++) at(i, points[i].value)];
    final line = smooth(offsets);
    final bottom = _ChartStyle.topGutter + plotHeight;
    final area = Path.from(line)
      ..lineTo(offsets.last.dx, bottom)
      ..lineTo(offsets.first.dx, bottom)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, _ChartStyle.topGutter), Offset(0, bottom), [
          style.accent.withValues(alpha: 0.22),
          style.accent.withValues(alpha: 0),
        ]),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = style.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    final index = hovered;
    if (index != null) {
      final point = offsets[index];
      canvas.drawLine(
        Offset(point.dx, _ChartStyle.topGutter),
        Offset(point.dx, bottom),
        Paint()
          ..color = style.grid
          ..strokeWidth = 1,
      );
      canvas.drawCircle(point, 6, Paint()..color = style.surface);
      canvas.drawCircle(point, 4, Paint()..color = style.accent);
    }
  }

  @override
  bool shouldRepaint(_AreaPainter old) {
    return old.points != points ||
        old.hovered != hovered ||
        old.showPrevious != showPrevious ||
        !old.style.equals(style);
  }
}

class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.points,
    required this.format,
    this.height = 260,
    this.showPrevious = false,
    this.previousLabel = 'Previous',
  });

  final List<SeriesPoint> points;
  final String Function(double value) format;
  final double height;
  final bool showPrevious;
  final String previousLabel;

  @override
  Widget build(BuildContext context) {
    return _ChartFrame(
      points: points,
      height: height,
      format: format,
      showPrevious: showPrevious,
      previousLabel: previousLabel,
      painter: (hovered, style) => _BarPainter(points, hovered, style, showPrevious),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.points, this.hovered, this.style, this.paired);

  final List<SeriesPoint> points;
  final int? hovered;
  final _ChartStyle style;
  final bool paired;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final peak = points.fold<double>(
      0,
      (max, point) => math.max(max, paired ? math.max(point.value, point.previous) : point.value),
    );
    final max = _niceMax(peak * 1.05);
    _paintAxes(canvas, size, style, points, max);

    final plotHeight = size.height - _ChartStyle.bottomGutter - _ChartStyle.topGutter;
    final plotWidth = size.width - _ChartStyle.leftGutter;
    final step = plotWidth / points.length;
    final barWidth = math.min(paired ? 14.0 : 28.0, step * (paired ? 0.3 : 0.56));
    final bottom = _ChartStyle.topGutter + plotHeight;

    void bar(double left, double value, Color color) {
      final height = plotHeight * value / max;
      if (height <= 0) return;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, bottom - height, barWidth, height),
          topLeft: Radius.circular(math.min(4, barWidth / 2)),
          topRight: Radius.circular(math.min(4, barWidth / 2)),
        ),
        Paint()..color = color,
      );
    }

    for (var i = 0; i < points.length; i++) {
      final center = _ChartStyle.leftGutter + step * (i + 0.5);
      final alpha = hovered == null || hovered == i ? 1.0 : 0.3;
      if (paired) {
        bar(center - barWidth - 2, points[i].value, style.accent.withValues(alpha: alpha));
        bar(center + 2, points[i].previous, style.previous.withValues(alpha: alpha));
      } else {
        bar(center - barWidth / 2, points[i].value, style.accent.withValues(alpha: alpha));
      }
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) {
    return old.points != points ||
        old.hovered != hovered ||
        old.paired != paired ||
        !old.style.equals(style);
  }
}

class DonutChart extends StatefulWidget {
  const DonutChart({
    super.key,
    required this.shares,
    required this.centerLabel,
    required this.centerValue,
    this.size = 168,
  });

  final List<Share> shares;
  final String centerLabel;
  final String centerValue;
  final double size;

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart> {
  int? _hovered;

  int? _hit(Offset position) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final offset = position - center;
    final distance = offset.distance;
    if (distance < widget.size * 0.3 || distance > widget.size / 2) return null;
    var angle = math.atan2(offset.dy, offset.dx) + math.pi / 2;
    if (angle < 0) angle += math.pi * 2;
    final total = widget.shares.fold<double>(0, (sum, share) => sum + share.value);
    var start = 0.0;
    for (var i = 0; i < widget.shares.length; i++) {
      final sweep = widget.shares[i].value / total * math.pi * 2;
      if (angle >= start && angle < start + sweep) return i;
      start += sweep;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = seriesColors(context, widget.shares.length);
    final hovered = _hovered;
    final label = hovered == null ? widget.centerLabel : widget.shares[hovered].label;
    final value = hovered == null
        ? widget.centerValue
        : '${(widget.shares[hovered].value * 100).round()}%';
    return MouseRegion(
      onHover: (event) => setState(() => _hovered = _hit(event.localPosition)),
      onExit: (_) => setState(() => _hovered = null),
      child: GestureDetector(
        onTapDown: (details) => setState(() => _hovered = _hit(details.localPosition)),
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _DonutPainter(widget.shares, palette, hovered, colors.surface),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  JadeText(value, style: context.text.h5, tabularFigures: true),
                  JadeText(label, style: context.text.xs.copyWith(color: colors.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.shares, this.palette, this.hovered, this.gap);

  final List<Share> shares;
  final List<Color> palette;
  final int? hovered;
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    final total = shares.fold<double>(0, (sum, share) => sum + share.value);
    if (total == 0) return;
    final stroke = size.width * 0.13;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - stroke / 2 - 4,
    );
    var start = -math.pi / 2;
    for (var i = 0; i < shares.length; i++) {
      final sweep = shares[i].value / total * math.pi * 2;
      final active = hovered == null || hovered == i;
      canvas.drawArc(
        hovered == i ? rect.inflate(3) : rect,
        start + 0.025,
        sweep - 0.05,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = hovered == i ? stroke + 4 : stroke
          ..strokeCap = StrokeCap.butt
          ..color = palette[i].withValues(alpha: active ? palette[i].a : palette[i].a * 0.35),
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) {
    return old.shares != shares || old.hovered != hovered || old.palette != palette;
  }
}

class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values, required this.color, this.height = 36});

  final List<double> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(painter: _SparkPainter(values, color), size: Size.infinite),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          size.width * i / (values.length - 1),
          size.height - 2 - (size.height - 4) * (values[i] - lo) / span,
        ),
    ];
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final mid = (points[i - 1].dx + points[i].dx) / 2;
      line.cubicTo(mid, points[i - 1].dy, mid, points[i].dy, points[i].dx, points[i].dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), [
          color.withValues(alpha: 0.2),
          color.withValues(alpha: 0),
        ]),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.values != values || old.color != color;
}
