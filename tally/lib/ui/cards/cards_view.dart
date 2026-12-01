import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:tally/app/finance_store.dart';
import 'package:tally/data/tally_data.dart';
import 'package:tally/models/finance_models.dart';
import 'package:tally/ui/widgets/page.dart';

class CardsView extends StatefulWidget {
  const CardsView({super.key});

  @override
  State<CardsView> createState() => _CardsViewState();
}

class _CardsViewState extends State<CardsView> {
  String _selected = TallyData.cards.first.id;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: FinanceStore.instance,
      builder: (context, _) {
        final store = FinanceStore.instance;
        final card = store.cards.firstWhere((card) => card.id == _selected);
        return FinancePage(
          title: 'Cards',
          actions: [
            Button.secondary(
              size: ButtonSize.sm,
              onPressed: () => ToastManager.show(
                context,
                title: const Text('Virtual card created'),
                description: const Text('It’s ready to use for online purchases.'),
              ),
              leading: const PlusIcon(),
              child: const Text('New virtual card'),
            ),
          ],
          children: [
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: store.cards.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = store.cards[index];
                  return _CardFace(
                    card: item,
                    isSelected: item.id == _selected,
                    onTap: () => setState(() => _selected = item.id),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Grid(
              spacing: 12,
              runSpacing: 12,
              children: [
                Col(
                  span: 12,
                  lg: 6,
                  child: Panel(
                    title: 'Spending limit',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: JadeText(
                                TallyData.money(card.spent),
                                style: context.text.h4,
                                tabularFigures: true,
                              ),
                            ),
                            JadeText(
                              'of ${TallyData.money(card.limit, cents: false)} this month',
                              style: context.text.sm.copyWith(color: colors.muted),
                            ),
                          ],
                        ),
                        ProgressBar(
                          value: (card.spent / card.limit).clamp(0, 1),
                          color: card.spent / card.limit > 0.85
                              ? ColorRoleToken.warning
                              : ColorRoleToken.accent,
                        ),
                        Slider(
                          value: card.limit,
                          min: 100,
                          max: 10000,
                          step: 100,
                          disabled: card.frozen,
                          onChanged: (value) => store.updateCard(
                            card.copyWith(
                              limit: value < card.spent ? card.spent.ceilToDouble() : value,
                            ),
                          ),
                        ),
                        JadeText(
                          'Drag to change the monthly limit. It can’t go below what you’ve already spent.',
                          style: context.text.xs.copyWith(color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                Col(
                  span: 12,
                  lg: 6,
                  child: Panel(
                    title: 'Controls',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 18,
                      children: [
                        Switch(
                          label: const Text('Freeze card'),
                          description: const Text('Block every new payment until you unfreeze it.'),
                          isSelected: card.frozen,
                          color: ColorRoleToken.danger,
                          onChanged: (value) {
                            store.updateCard(card.copyWith(frozen: value));
                            ToastManager.show(
                              context,
                              title: Text(value ? '${card.name} frozen' : '${card.name} unfrozen'),
                            );
                          },
                        ),
                        Switch(
                          label: const Text('Online payments'),
                          description: const Text('Allow purchases on websites and in apps.'),
                          isSelected: card.online,
                          disabled: card.frozen,
                          onChanged: (value) => store.updateCard(card.copyWith(online: value)),
                        ),
                        Switch(
                          label: const Text('Contactless'),
                          description: const Text('Tap to pay in shops.'),
                          isSelected: card.contactless,
                          disabled: card.frozen,
                          onChanged: (value) => store.updateCard(card.copyWith(contactless: value)),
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

class _CardFace extends StatelessWidget {
  const _CardFace({required this.card, required this.isSelected, required this.onTap});

  final PaymentCard card;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = colors.accent.base;
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${card.name} ending ${card.last4}',
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isSelected ? 1 : 0.55,
            child: AspectRatio(
              aspectRatio: 1.586,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(context.radii.r3xl),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: card.frozen
                        ? [colors.borderTertiary, colors.borderSecondary]
                        : [
                            base,
                            Color.lerp(
                              base,
                              context.isDark ? colors.background : colors.backgroundInverse,
                              0.5,
                            )!,
                          ],
                  ),
                  boxShadow: isSelected ? context.shadows.lg : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Builder(
                    builder: (context) {
                      final foreground = card.frozen ? colors.foreground : colors.accent.foreground;
                      TextStyle on(TextStyle style) => style.copyWith(color: foreground);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: JadeText('Tally', style: on(context.text.base))),
                              HugeIcon(
                                icon: card.frozen
                                    ? HugeIcons.strokeRoundedSnow
                                    : HugeIcons.strokeRoundedNfc,
                                size: 20,
                                color: foreground,
                              ),
                            ],
                          ),
                          const Spacer(),
                          JadeText(
                            '••••  ••••  ••••  ${card.last4}',
                            style: on(context.text.base),
                            tabularFigures: true,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: JadeText(card.name, style: on(context.text.xs))),
                              JadeText(
                                card.expiry,
                                style: on(context.text.xs),
                                tabularFigures: true,
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
