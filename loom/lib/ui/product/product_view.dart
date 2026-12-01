import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/app/shop_store.dart';
import 'package:loom/data/loom_data.dart';
import 'package:loom/models/shop_models.dart';
import 'package:loom/ui/cart/cart_view.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';

Future<void> openProduct(BuildContext context, Product product) {
  return push<void>(
    context: context,
    rootNavigator: true,
    builder: (_) => ProductView(product: product),
  );
}

class ProductView extends StatefulWidget {
  const ProductView({super.key, required this.product});

  final Product product;

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  late Swatch? _swatch = widget.product.swatches.firstOrNull;
  String? _size;
  int _quantity = 1;
  bool _sizeMissing = false;

  Product get product => widget.product;

  void _add() {
    if (product.sizes.isNotEmpty && _size == null) {
      setState(() => _sizeMissing = true);
      return;
    }
    ShopStore.instance.add(product, quantity: _quantity, swatch: _swatch, size: _size);
    ToastManager.show(
      context,
      title: Text('Added to your bag'),
      description: Text('${product.name}${_size == null ? '' : ' · $_size'}'),
      color: ColorRoleToken.success,
      action: Button.ghost(
        size: ButtonSize.sm,
        onPressed: () => showCart(context),
        child: const Text('View bag'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final related = LoomData.products
        .where((item) => item.department == product.department && item.id != product.id)
        .take(4)
        .toList();

    final gallery = Column(
      spacing: 10,
      children: [
        AspectRatio(
          aspectRatio: 4 / 5,
          child: Stack(
            children: [
              Positioned.fill(child: Photo(id: product.photo, width: 1200)),
              Positioned(right: 14, top: 14, child: SaveButton(product: product)),
            ],
          ),
        ),
      ],
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            JadeText(
              product.department.label,
              style: context.text.sm.copyWith(color: colors.muted),
            ),
            JadeText(product.name, style: context.text.h4),
            Row(
              spacing: 10,
              children: [
                JadeText(
                  LoomData.price(product.price),
                  style: context.text.lg,
                  tabularFigures: true,
                ),
                if (product.compareAt case final compareAt?) ...[
                  JadeText(
                    LoomData.price(compareAt),
                    style: context.text.base.copyWith(
                      color: colors.muted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  Chip(
                    size: SizeToken.sm,
                    color: ColorRoleToken.danger,
                    label: Text('Save ${LoomData.price(compareAt - product.price)}'),
                  ),
                ],
              ],
            ),
            Row(
              spacing: 8,
              children: [
                Rating(value: product.rating, size: SizeToken.sm),
                JadeText(
                  '${product.rating} · ${product.reviewCount} reviews',
                  style: context.text.sm.copyWith(color: colors.muted),
                ),
              ],
            ),
          ],
        ),
        JadeText(
          product.description,
          style: context.text.base.copyWith(color: colors.muted, height: 1.6),
        ),
        if (product.swatches.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              JadeText('Colour · ${_swatch?.name}', style: context.text.sm),
              ColorSwatchPicker(
                colors: [for (final swatch in product.swatches) swatch.color],
                value: _swatch?.color,
                onChanged: (color) => setState(
                  () => _swatch = product.swatches.firstWhere((swatch) => swatch.color == color),
                ),
              ),
            ],
          ),
        if (product.sizes.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                children: [
                  Expanded(child: JadeText('Size', style: context.text.sm)),
                  Link(
                    onPressed: () =>
                        ToastManager.show(context, title: const Text('Size guide coming soon')),
                    child: const Text('Size guide'),
                  ),
                ],
              ),
              ToggleButtonGroup(
                isDetached: true,
                selectedValue: _size,
                onChanged: (value) => setState(() {
                  _size = value as String?;
                  _sizeMissing = false;
                }),
                children: [
                  for (final size in product.sizes) ToggleButton(value: size, child: Text(size)),
                ],
              ),
              if (_sizeMissing)
                JadeText(
                  'Choose a size first',
                  style: context.text.sm.copyWith(color: colors.danger.softForeground),
                ),
            ],
          ),
        Row(
          spacing: 10,
          children: [
            SizedBox(
              width: 132,
              child: NumberField(
                value: _quantity,
                minValue: 1,
                maxValue: 10,
                onChanged: (value) => setState(() => _quantity = value.toInt()),
              ),
            ),
            Expanded(
              child: Button.primary(
                size: ButtonSize.lg,
                fullWidth: true,
                onPressed: _add,
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedShoppingBagAdd),
                child: Text('Add to bag · ${LoomData.price(product.price * _quantity)}'),
              ),
            ),
          ],
        ),
        Surface(
          variant: SurfaceVariant.secondary,
          shadows: context.shadows.field,
          radius: RadiusToken.r2xl,
          padding: const EdgeInsets.all(14),
          child: Column(
            spacing: 10,
            children: [
              for (final (icon, text) in [
                (
                  HugeIcons.strokeRoundedDeliveryTruck01,
                  'Free delivery over ${LoomData.price(LoomData.freeShippingThreshold)}',
                ),
                (HugeIcons.strokeRoundedRotateLeft01, 'Free returns within 30 days'),
              ])
                Row(
                  spacing: 10,
                  children: [
                    HugeIcon(icon: icon, size: 18, color: colors.muted),
                    Expanded(child: JadeText(text, style: context.text.sm)),
                  ],
                ),
            ],
          ),
        ),
        Accordion(
          allowMultiple: true,
          children: [
            AccordionItem(
              title: const Text('Details'),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  for (final detail in product.details)
                    JadeText('• $detail', style: context.text.sm.copyWith(color: colors.muted)),
                ],
              ),
            ),
            AccordionItem(
              title: Text('Reviews (${product.reviewCount})'),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  for (final review in LoomData.reviews)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            Rating(value: review.rating, size: SizeToken.xs),
                            JadeText(
                              '${review.author} · ${review.date}',
                              style: context.text.xs.copyWith(color: colors.muted),
                            ),
                          ],
                        ),
                        JadeText(review.body, style: context.text.sm),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(product.name), actions: const [CartButton()]),
      maxBodyWidth: 1200,
      scrollBody: ScrollBody(
        padding: EdgeInsets.fromLTRB(isMobile ? 16 : 32, 8, isMobile ? 16 : 32, 48),
        children: [
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [gallery, info],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 48,
              children: [
                Expanded(flex: 6, child: gallery),
                Expanded(flex: 5, child: info),
              ],
            ),
          if (related.isNotEmpty) ...[
            const SizedBox(height: 56),
            JadeText('You may also like', style: context.text.h5),
            const SizedBox(height: 16),
            ProductGrid(products: related),
          ],
        ],
      ),
    );
  }
}
