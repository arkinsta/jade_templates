import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:muse/app/chat_store.dart';
import 'package:muse/models/chat_models.dart';

class MessageView extends StatelessWidget {
  const MessageView({super.key, required this.message, required this.isLast});

  final Message message;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return message.role == Role.user
        ? _UserBubble(message: message)
        : _AssistantMessage(message: message, isLast: isLast);
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.message});

  final Message message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Surface(
          color: context.colors.surfaceSecondary,
          shadows: context.shadows.field,
          radius: RadiusToken.r2xl,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: SelectableText(message.plainText, style: context.text.sm),
        ),
      ),
    );
  }
}

class _AssistantMessage extends StatelessWidget {
  const _AssistantMessage({required this.message, required this.isLast});

  final Message message;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = ChatStore.instance;
    final pending = message.parts.isEmpty;
    final busy = isLast && store.status != ChatStatus.ready;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Surface(
          color: colors.surfaceSecondary,
          shadows: context.shadows.field,
          radius: RadiusToken.full,
          width: 28,
          height: 28,
          alignment: Alignment.center,
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedSparkles,
            size: 15,
            color: colors.accent.base,
          ),
        ),
        Expanded(
          child: pending
              ? const _Thinking()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    for (final part in message.parts) _part(context, part),
                    if (!busy) _Actions(message: message, isLast: isLast),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _part(BuildContext context, Part part) {
    return switch (part) {
      TextPart(:final markdown) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: DefaultTextStyle.merge(
          style: context.text.sm.copyWith(height: 1.65),
          child: JadeText(markdown, selectable: true),
        ),
      ),
      ToolPart() => _ToolCall(part: part),
      ChartPart() => _ChartCard(part: part),
      TablePart() => _TableCard(part: part),
      SourcesPart() => _Sources(part: part),
    };
  }
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 6),
      child: SkeletonGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Skeleton(width: 320, height: 10, radius: RadiusToken.full),
            Skeleton(width: 260, height: 10, radius: RadiusToken.full),
            Skeleton(width: 180, height: 10, radius: RadiusToken.full),
          ],
        ),
      ),
    );
  }
}

class _ToolCall extends StatefulWidget {
  const _ToolCall({required this.part});

  final ToolPart part;

  @override
  State<_ToolCall> createState() => _ToolCallState();
}

class _ToolCallState extends State<_ToolCall> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Surface(
          color: colors.surfaceSecondary,
          shadows: context.shadows.field,
          radius: RadiusToken.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _open = !_open),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    child: Row(
                      spacing: 8,
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedDatabase01,
                          size: 15,
                          color: colors.muted,
                        ),
                        Expanded(
                          child: JadeText(
                            widget.part.title,
                            style: context.text.xs.copyWith(color: colors.muted),
                          ),
                        ),
                        AnimatedRotation(
                          turns: _open ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: ChevronDownIcon(size: 14, color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _open
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 6,
                          children: [
                            for (final step in widget.part.steps)
                              Row(
                                spacing: 8,
                                children: [
                                  CheckIcon(size: 12, color: colors.success.base),
                                  Expanded(child: JadeText(step, style: context.text.xs)),
                                ],
                              ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatefulWidget {
  const _ChartCard({required this.part});

  final ChartPart part;

  @override
  State<_ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<_ChartCard> {
  int? _hovered;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bars = widget.part.bars;
    final peak = bars.map((bar) => bar.$2).reduce(math.max);
    final total = bars.fold<double>(0, (sum, bar) => sum + bar.$2);
    final number = NumberFormat.decimalPattern();
    final hovered = _hovered;
    return Surface(
      color: colors.surface,
      radius: RadiusToken.r2xl,
      shadows: context.shadows.sm,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JadeText(widget.part.title, style: context.text.sm),
                    JadeText(
                      widget.part.caption,
                      style: context.text.xs.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  JadeText(
                    number.format(hovered == null ? total : bars[hovered].$2),
                    style: context.text.lg,
                    tabularFigures: true,
                  ),
                  JadeText(
                    hovered == null ? 'Total' : bars[hovered].$1,
                    style: context.text.xs.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 10,
              children: [
                for (final (i, (label, value)) in bars.indexed)
                  Expanded(
                    child: MouseRegion(
                      onEnter: (_) => setState(() => _hovered = i),
                      onExit: (_) => setState(() => _hovered = null),
                      child: GestureDetector(
                        onTap: () => setState(() => _hovered = _hovered == i ? null : i),
                        child: Semantics(
                          label: '$label ${number.format(value)}',
                          child: Column(
                            spacing: 8,
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: value / peak,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 150),
                                      decoration: BoxDecoration(
                                        color: hovered == null || hovered == i
                                            ? colors.accent.base
                                            : colors.accent.soft,
                                        borderRadius: BorderRadius.circular(context.radii.lg),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              JadeText(label, style: context.text.xs.copyWith(color: colors.muted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TableCard extends StatelessWidget {
  const _TableCard({required this.part});

  final TablePart part;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppTable(
      cellPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      columns: [for (final column in part.columns) TableColumn(title: Text(column))],
      rows: [
        for (final row in part.rows)
          TableRowData(
            cells: [
              for (final (i, cell) in row.indexed)
                JadeText(
                  cell,
                  style: context.text.sm.copyWith(
                    color: cell.startsWith('+')
                        ? colors.success.softForeground
                        : (cell.startsWith('−') ? colors.danger.softForeground : null),
                  ),
                  tabularFigures: i > 0,
                ),
            ],
          ),
      ],
    );
  }
}

class _Sources extends StatelessWidget {
  const _Sources({required this.part});

  final SourcesPart part;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (title, detail) in part.sources)
          Tooltip(
            message: detail,
            delay: const Duration(milliseconds: 300),
            child: Chip(
              size: SizeToken.sm,
              variant: ChipVariant.secondary,
              leading: HugeIcon(icon: HugeIcons.strokeRoundedLink01, size: 12, color: colors.muted),
              label: Text(title),
            ),
          ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.message, required this.isLast});

  final Message message;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = ChatStore.instance;
    Widget action(String label, Widget icon, VoidCallback onPressed) {
      return Tooltip(
        message: label,
        delay: const Duration(milliseconds: 400),
        child: IconButton(
          variant: ButtonVariant.ghost,
          size: ButtonSize.sm,
          semanticLabel: label,
          onPressed: onPressed,
          icon: icon,
        ),
      );
    }

    HugeIcon icon(List<List<dynamic>> data, {bool active = false}) =>
        HugeIcon(icon: data, size: 16, color: active ? colors.accent.base : colors.muted);

    return Row(
      children: [
        action('Copy', icon(HugeIcons.strokeRoundedCopy01), () {
          Clipboard.setData(ClipboardData(text: message.plainText));
          ToastManager.show(context, title: const Text('Copied to clipboard'));
        }),
        action(
          'Good response',
          icon(HugeIcons.strokeRoundedThumbsUp, active: message.reaction == Reaction.up),
          () => store.react(message, Reaction.up),
        ),
        action(
          'Bad response',
          icon(HugeIcons.strokeRoundedThumbsDown, active: message.reaction == Reaction.down),
          () => store.react(message, Reaction.down),
        ),
        if (isLast) action('Regenerate', icon(HugeIcons.strokeRoundedRefresh), store.regenerate),
      ],
    );
  }
}
