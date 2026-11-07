import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/app/shop_store.dart';
import 'package:loom/data/loom_data.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';

class WishlistContents extends StatelessWidget {
  const WishlistContents({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: ShopStore.instance,
      builder: (context, _) {
        final saved = LoomData.products.where(ShopStore.instance.isSaved).toList();
        if (saved.isEmpty) {
          return EmptyState(
            leading: HugeIcon(
              icon: HugeIcons.strokeRoundedFavourite,
              size: 32,
              color: colors.muted,
            ),
            title: const Text('Nothing saved yet'),
            description: const Text('Tap the heart on anything you like to keep it here.'),
          );
        }
        return ProductGrid(products: saved);
      },
    );
  }
}

class WishlistTab extends StatelessWidget {
  const WishlistTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: AppBar(centerTitle: false, title: Text('Wishlist'), actions: [ThemeToggle()]),
      scrollBody: ScrollBody(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [WishlistContents()],
      ),
    );
  }
}
