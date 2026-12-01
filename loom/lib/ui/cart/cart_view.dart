import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/app/shop_store.dart';
import 'package:loom/data/loom_data.dart';
import 'package:loom/ui/checkout/checkout_view.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';

Future<void> showCart(BuildContext context) {
  return showDrawer<void>(
    context: context,
    builder: (drawer) => Drawer(
      size: context.breakpoint.isMobile ? context.screenWidth : 420,
      header: JadeText('Your bag', style: drawer.text.h5),
      body: CartContents(onCheckout: () => Navigator.pop(drawer)),
    ),
  );
}

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ShopStore.instance,
      builder: (context, _) {
        final count = ShopStore.instance.count;
        return Badge(
          isInvisible: count == 0,
          color: ColorRoleToken.accent,
          size: SizeToken.sm,
          content: Text('$count'),
          child: IconButton(
            variant: ButtonVariant.ghost,
            size: ButtonSize.sm,
            semanticLabel: 'Bag, $count items',
            onPressed: () => showCart(context),
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedShoppingBag02),
          ),
        );
      },
    );
  }
}

class CartContents extends StatelessWidget {
  const CartContents({super.key, this.onCheckout});

  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: ShopStore.instance,
      builder: (context, _) {
        final store = ShopStore.instance;
        if (store.cart.isEmpty) {
          return EmptyState(
            leading: HugeIcon(
              icon: HugeIcons.strokeRoundedShoppingBag02,
              size: 32,
              color: colors.muted,
            ),
            title: const Text('Your bag is empty'),
            description: const Text('Things you add will wait for you here.'),
          );
        }
        final remaining = LoomData.freeShippingThreshold - store.subtotal;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Surface(
              variant: SurfaceVariant.secondary,
              shadows: context.shadows.field,
              radius: RadiusToken.xl,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  JadeText(
                    remaining > 0
                        ? 'Add ${LoomData.money(remaining)} more for free delivery'
                        : 'You’ve unlocked free delivery',
                    style: context.text.sm,
                  ),
                  ProgressBar(
                    value: (store.subtotal / LoomData.freeShippingThreshold).clamp(0, 1),
                    size: SizeToken.sm,
                    color: remaining > 0 ? ColorRoleToken.accent : ColorRoleToken.success,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: store.cart.length,
                separatorBuilder: (_, _) => const Separator(),
                itemBuilder: (context, index) {
                  final line = store.cart[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        SizedBox(
                          width: 72,
                          height: 90,
                          child: Photo(id: line.product.photo, radius: RadiusToken.xl, width: 200),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: JadeText(line.product.name, style: context.text.sm),
                                  ),
                                  JadeText(
                                    LoomData.money(line.total),
                                    style: context.text.sm,
                                    tabularFigures: true,
                                  ),
                                ],
                              ),
                              if (line.variant.isNotEmpty)
                                JadeText(
                                  line.variant,
                                  style: context.text.xs.copyWith(color: colors.muted),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 136,
                                    child: NumberField(
                                      value: line.quantity,
                                      minValue: 0,
                                      maxValue: 10,
                                      onChanged: (value) => store.setQuantity(line, value.toInt()),
                                    ),
                                  ),
                                  const Spacer(),
                                  Link(
                                    onPressed: () => store.setQuantity(line, 0),
                                    child: const Text('Remove'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Separator(),
            const SizedBox(height: 12),
            for (final (label, value) in [
              ('Subtotal', LoomData.money(store.subtotal)),
              ('Delivery', store.shipping == 0 ? 'Free' : LoomData.money(store.shipping)),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: JadeText(label, style: context.text.sm.copyWith(color: colors.muted)),
                    ),
                    JadeText(value, style: context.text.sm, tabularFigures: true),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(child: JadeText('Total', style: context.text.base)),
                JadeText(LoomData.money(store.total), style: context.text.lg, tabularFigures: true),
              ],
            ),
            const SizedBox(height: 14),
            Button.primary(
              size: ButtonSize.lg,
              fullWidth: true,
              onPressed: () {
                onCheckout?.call();
                push<void>(
                  context: context,
                  rootNavigator: true,
                  builder: (_) => const CheckoutView(),
                );
              },
              child: const Text('Checkout'),
            ),
          ],
        );
      },
    );
  }
}

class BagTab extends StatelessWidget {
  const BagTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppBar(centerTitle: false, title: Text('Bag'), actions: [ThemeToggle()]),
      body: Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 110), child: CartContents()),
    );
  }
}
