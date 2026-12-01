import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/app/settings.dart';
import 'package:loom/app/shop_store.dart';
import 'package:loom/data/loom_data.dart';
import 'package:loom/models/shop_models.dart';
import 'package:loom/ui/product/product_view.dart';

class Photo extends StatelessWidget {
  const Photo({super.key, required this.id, this.radius = RadiusToken.r2xl, this.width = 900});

  static bool useCache = true;

  final String id;
  final RadiusToken radius;
  final int width;

  @override
  Widget build(BuildContext context) {
    return AppImage(
      src: LoomData.photo(id, width: width),
      radius: radius,
      useCache: useCache,
      width: double.infinity,
      height: double.infinity,
      placeholder: Skeleton(radius: radius, width: double.infinity, height: double.infinity),
      fallback: Surface(
        variant: SurfaceVariant.secondary,
        radius: radius,
        alignment: Alignment.center,
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedImage01,
          size: 24,
          color: context.colors.muted,
        ),
      ),
    );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.product, this.onSurface = true});

  final Product product;
  final bool onSurface;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: ShopStore.instance,
      builder: (context, _) {
        final saved = ShopStore.instance.isSaved(product);
        return CircleButton(
          size: ButtonSize.sm,
          variant: onSurface ? ButtonVariant.secondary : ButtonVariant.tertiary,
          semanticLabel: saved ? 'Remove from wishlist' : 'Save to wishlist',
          onPressed: () => ShopStore.instance.toggleSaved(product),
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedFavourite,
            size: 16,
            color: saved ? colors.danger.base : colors.foreground,
          ),
        );
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: () => openProduct(context, product),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Semantics(
          button: true,
          label: '${product.name}, ${LoomData.price(product.price)}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: Stack(
                  children: [
                    Positioned.fill(child: Photo(id: product.photo, width: 600)),
                    if (product.isNew || product.onSale)
                      Positioned(
                        left: 10,
                        top: 10,
                        child: Chip(
                          size: SizeToken.sm,
                          variant: product.onSale ? ChipVariant.solid : ChipVariant.secondary,
                          color: product.onSale ? ColorRoleToken.danger : ColorRoleToken.default_,
                          label: Text(product.onSale ? 'Sale' : 'New'),
                        ),
                      ),
                    Positioned(right: 8, top: 8, child: SaveButton(product: product)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  JadeText(
                    product.name,
                    style: context.text.sm,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    spacing: 4,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          children: [
                            JadeText(
                              LoomData.price(product.price),
                              style: context.text.sm,
                              tabularFigures: true,
                            ),
                            if (product.compareAt case final compareAt?)
                              JadeText(
                                LoomData.price(compareAt),
                                style: context.text.sm.copyWith(
                                  color: colors.muted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                          ],
                        ),
                      ),
                      StarIcon(size: 12, color: colors.warning.base),
                      JadeText(
                        product.rating.toStringAsFixed(1),
                        style: context.text.xs.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                  if (product.swatches.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        spacing: 4,
                        children: [
                          for (final swatch in product.swatches)
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: swatch.color,
                                shape: BoxShape.circle,
                                border: Border.all(color: colors.border),
                              ),
                            ),
                        ],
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

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return Grid(
      spacing: 16,
      runSpacing: 28,
      children: [
        for (final product in products)
          Col(span: 6, md: 4, lg: 3, child: ProductCard(product: product)),
      ],
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return IconButton(
      variant: ButtonVariant.ghost,
      size: ButtonSize.sm,
      semanticLabel: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => Settings.instance.toggleBrightness(context.theme.brightness),
      icon: HugeIcon(icon: isDark ? HugeIcons.strokeRoundedSun03 : HugeIcons.strokeRoundedMoon02),
    );
  }
}
