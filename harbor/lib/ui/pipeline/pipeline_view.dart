import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/app/crm_store.dart';
import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/models/crm_models.dart';
import 'package:harbor/ui/pipeline/deal_details.dart';
import 'package:harbor/ui/widgets/page.dart';

class PipelineView extends StatelessWidget {
  const PipelineView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.breakpoint.isMobile;
    return ListenableBuilder(
      listenable: CrmStore.instance,
      builder: (context, _) {
        final store = CrmStore.instance;
        return CrmPage(
          title: 'Pipeline',
          subtitle:
              '${store.open.length} open deals worth ${HarborData.money(store.pipeline)}. Drag a card to change its stage.',
          scrolls: false,
          actions: [
            Button.primary(
              size: ButtonSize.sm,
              onPressed: () => _addDeal(context),
              leading: const PlusIcon(),
              child: const Text('New deal'),
            ),
          ],
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final gutter = isMobile ? 16.0 : 24.0;
                  final padding = EdgeInsets.fromLTRB(gutter, 0, gutter, isMobile ? 120 : 24);
                  final fits = constraints.maxWidth - gutter * 2 >= Stage.values.length * 210;
                  if (fits) {
                    return Padding(
                      padding: padding,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          for (final stage in Stage.values)
                            Expanded(
                              child: _Column(stage: stage, deals: store.inStage(stage)),
                            ),
                        ],
                      ),
                    );
                  }
                  return ListView(
                    scrollDirection: Axis.horizontal,
                    padding: padding,
                    children: [
                      for (final stage in Stage.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: SizedBox(
                            width: 280,
                            child: _Column(stage: stage, deals: store.inStage(stage)),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addDeal(BuildContext context) async {
    final added = await showDialog<bool>(context: context, builder: (_) => const _NewDealDialog());
    if (added == true && context.mounted) {
      ToastManager.show(context, title: const Text('Deal added'), color: ColorRoleToken.success);
    }
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.stage, required this.deals});

  final Stage stage;
  final List<Deal> deals;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = deals.fold<double>(0, (sum, deal) => sum + deal.amount);
    return DragTarget<String>(
      onWillAcceptWithDetails: (details) => CrmStore.instance.deal(details.data).stage != stage,
      onAcceptWithDetails: (details) {
        CrmStore.instance.move(details.data, stage);
        ToastManager.show(context, title: Text('Moved to ${stage.label}'));
      },
      builder: (context, candidates, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: candidates.isNotEmpty ? colors.accent.soft : colors.surfaceSecondary,
          borderRadius: BorderRadius.circular(context.radii.r2xl),
          boxShadow: candidates.isEmpty ? context.shadows.field : null,
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
              child: Row(
                spacing: 8,
                children: [
                  Flexible(
                    child: JadeText(
                      stage.label,
                      style: context.text.sm,
                      weight: FontWeight.w500,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  JadeText('${deals.length}', style: context.text.xs.copyWith(color: colors.muted)),
                  const Spacer(),
                  JadeText(
                    HarborData.money(total),
                    style: context.text.xs.copyWith(color: colors.muted),
                    tabularFigures: true,
                  ),
                ],
              ),
            ),
            Expanded(
              child: deals.isEmpty
                  ? Center(
                      child: JadeText(
                        'Drop deals here',
                        style: context.text.xs.copyWith(color: colors.muted),
                      ),
                    )
                  : ListView.separated(
                      itemCount: deals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _DraggableCard(deal: deals[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraggableCard extends StatelessWidget {
  const _DraggableCard({required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final card = _DealCard(deal: deal);
    final feedback = SizedBox(
      width: 264,
      child: Transform.rotate(angle: 0.02, child: _DealCard(deal: deal, lifted: true)),
    );
    final placeholder = Opacity(opacity: 0.35, child: card);
    if (context.isTouch) {
      return LongPressDraggable<String>(
        data: deal.id,
        feedback: feedback,
        childWhenDragging: placeholder,
        child: card,
      );
    }
    return Draggable<String>(
      data: deal.id,
      feedback: feedback,
      childWhenDragging: placeholder,
      child: MouseRegion(cursor: SystemMouseCursors.grab, child: card),
    );
  }
}

class _DealCard extends StatelessWidget {
  const _DealCard({required this.deal, this.lifted = false});

  final Deal deal;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Card(
      isPressable: !lifted,
      onPressed: () => showDealDetails(context, deal.id),
      shadows: lifted ? context.shadows.lg : context.shadows.sm,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 8,
            children: [
              AccountMark(name: deal.account.name, size: 22),
              Expanded(
                child: JadeText(
                  deal.account.name,
                  style: context.text.xs.copyWith(color: colors.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (deal.health != Health.onTrack) HealthChip(health: deal.health),
            ],
          ),
          JadeText(deal.title, style: context.text.sm),
          Row(
            spacing: 6,
            children: [
              JadeText(HarborData.money(deal.amount), style: context.text.sm, tabularFigures: true),
              const Spacer(),
              HugeIcon(icon: HugeIcons.strokeRoundedCalendar03, size: 13, color: colors.muted),
              Flexible(
                child: JadeText(
                  HarborData.date(deal.closeDate),
                  style: context.text.xs.copyWith(color: colors.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Avatar(name: deal.owner, size: SizeToken.xs),
            ],
          ),
        ],
      ),
    );
  }
}

class _NewDealDialog extends StatefulWidget {
  const _NewDealDialog();

  @override
  State<_NewDealDialog> createState() => _NewDealDialogState();
}

class _NewDealDialogState extends State<_NewDealDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  Account _account = HarborData.accounts.first;
  Stage _stage = Stage.lead;
  String _owner = HarborData.userName;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    CrmStore.instance.addDeal(
      title: _title.text.trim(),
      account: _account,
      amount: double.parse(_amount.text.replaceAll(',', '')),
      stage: _stage,
      owner: _owner,
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      title: const Text('New deal'),
      body: FormScope(
        formKey: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Input(
              controller: _title,
              autofocus: true,
              label: const Text('Deal name'),
              placeholder: 'Platform rollout',
              validator: (value) => (value ?? '').trim().isEmpty ? 'Name the deal' : null,
            ),
            Select<Account>(
              label: const Text('Account'),
              value: _account,
              items: [
                for (final account in HarborData.accounts)
                  SelectItem(value: account, label: account.name),
              ],
              onChanged: (value) => setState(() => _account = value ?? _account),
            ),
            Input(
              controller: _amount,
              label: const Text('Amount'),
              placeholder: '120000',
              prefix: const Text(r'$'),
              keyboardType: TextInputType.number,
              validator: (value) {
                final amount = double.tryParse((value ?? '').replaceAll(',', ''));
                return amount == null || amount <= 0 ? 'Enter an amount' : null;
              },
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Select<Stage>(
                    label: const Text('Stage'),
                    value: _stage,
                    items: [
                      for (final stage in Stage.values)
                        SelectItem(value: stage, label: stage.label),
                    ],
                    onChanged: (value) => setState(() => _stage = value ?? _stage),
                  ),
                ),
                Expanded(
                  child: Select<String>(
                    label: const Text('Owner'),
                    value: _owner,
                    items: [
                      for (final owner in HarborData.owners) SelectItem(value: owner, label: owner),
                    ],
                    onChanged: (value) => setState(() => _owner = value ?? _owner),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      footer: DialogActions(
        children: [
          Button.ghost(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          Button.primary(onPressed: _save, child: const Text('Add deal')),
        ],
      ),
    );
  }
}
