import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/app/crm_store.dart';
import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/models/crm_models.dart';
import 'package:harbor/ui/widgets/page.dart';

Future<void> showDealDetails(BuildContext context, String id) {
  if (context.breakpoint.isMobile) {
    return showBottomSheet<void>(
      context: context,
      builder: (sheet) => BottomSheet(
        body: SingleChildScrollView(child: _DealDetails(id: id)),
      ),
    );
  }
  return showDrawer<void>(
    context: context,
    builder: (drawer) => Drawer(
      size: 440,
      body: SingleChildScrollView(child: _DealDetails(id: id)),
    ),
  );
}

class _DealDetails extends StatefulWidget {
  const _DealDetails({required this.id});

  final String id;

  @override
  State<_DealDetails> createState() => _DealDetailsState();
}

class _DealDetailsState extends State<_DealDetails> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _addNote() {
    final text = _note.text.trim();
    if (text.isEmpty) return;
    CrmStore.instance.addNote(widget.id, text);
    _note.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: CrmStore.instance,
      builder: (context, _) {
        final deal = CrmStore.instance.deal(widget.id);
        final facts = [
          ('Amount', HarborData.fullMoney(deal.amount)),
          ('Close date', HarborData.date(deal.closeDate)),
          ('Owner', deal.owner),
          ('Industry', deal.account.industry),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 22,
          children: [
            Row(
              spacing: 12,
              children: [
                AccountMark(name: deal.account.name, size: 40),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JadeText(deal.title, style: context.text.lg, weight: FontWeight.w500),
                      JadeText(
                        '${deal.account.name} · ${deal.account.city}',
                        style: context.text.xs.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                ),
                HealthChip(health: deal.health),
              ],
            ),
            Select<Stage>(
              label: const Text('Stage'),
              value: deal.stage,
              items: [
                for (final stage in Stage.values) SelectItem(value: stage, label: stage.label),
              ],
              onChanged: (stage) {
                if (stage != null) CrmStore.instance.move(deal.id, stage);
              },
            ),
            Grid(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, value) in facts)
                  Col(
                    span: 6,
                    child: Surface(
                      variant: SurfaceVariant.secondary,
                      radius: RadiusToken.xl,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          JadeText(label, style: context.text.xs.copyWith(color: colors.muted)),
                          JadeText(value, style: context.text.sm, tabularFigures: true),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                JadeText('Add a note', style: context.text.sm, weight: FontWeight.w500),
                TextArea(
                  controller: _note,
                  placeholder: 'What happened on the last call?',
                  minLines: 2,
                  maxLines: 5,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Button.secondary(
                    size: ButtonSize.sm,
                    onPressed: _addNote,
                    child: const Text('Save note'),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                JadeText('Activity', style: context.text.sm, weight: FontWeight.w500),
                Timeline(
                  dense: true,
                  items: [
                    for (final (i, activity) in deal.activities.indexed)
                      TimelineItem(
                        color: activity.color,
                        isCurrent: i == 0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            JadeText(activity.title, style: context.text.sm),
                            JadeText(
                              HarborData.relative(activity.when),
                              style: context.text.xs.copyWith(color: colors.muted),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
