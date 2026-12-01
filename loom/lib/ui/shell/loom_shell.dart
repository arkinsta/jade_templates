import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/app/shop_store.dart';
import 'package:loom/models/shop_models.dart';
import 'package:loom/ui/cart/cart_view.dart';
import 'package:loom/ui/shop/shop_view.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';
import 'package:loom/ui/wishlist/wishlist_view.dart';

class LoomShell extends StatefulWidget {
  const LoomShell({super.key});

  @override
  State<LoomShell> createState() => _LoomShellState();
}

class _LoomShellState extends State<LoomShell> {
  final _controller = TabScaffoldController();
  Department? _department;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.screenWidth >= 900) return _desktop(context);
    return ListenableBuilder(
      listenable: ShopStore.instance,
      builder: (context, _) => TabScaffold(
        controller: _controller,
        tabCount: 3,
        tabBar: BottomTabBar(
          currentIndex: _controller.index,
          onChanged: (index) => setState(() => _controller.index = index),
          items: [
            const BottomTabBarItem(
              icon: HugeIcon(icon: HugeIcons.strokeRoundedStore01),
              label: 'Shop',
            ),
            const BottomTabBarItem(
              icon: HugeIcon(icon: HugeIcons.strokeRoundedFavourite),
              label: 'Wishlist',
            ),
            BottomTabBarItem(
              icon: Badge(
                isInvisible: ShopStore.instance.count == 0,
                size: SizeToken.sm,
                color: ColorRoleToken.accent,
                content: Text('${ShopStore.instance.count}'),
                child: const HugeIcon(icon: HugeIcons.strokeRoundedShoppingBag02),
              ),
              label: 'Bag',
            ),
          ],
        ),
        builder: (context, index) => switch (index) {
          0 => Scaffold(
            appBar: AppBar(
              centerTitle: false,
              title: const _Brand(),
              actions: const [ThemeToggle()],
            ),
            scrollBody: ScrollBody(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
              children: [ShopView(department: _department, onDepartment: _setDepartment)],
            ),
          ),
          1 => const WishlistTab(),
          _ => const BagTab(),
        },
      ),
    );
  }

  void _setDepartment(Department? department) => setState(() => _department = department);

  Widget _desktop(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      body: Column(
        children: [
          Navbar(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            brand: GestureDetector(
              onTap: () => _setDepartment(null),
              child: const MouseRegion(cursor: SystemMouseCursors.click, child: _Brand()),
            ),
            content: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                for (final department in Department.values)
                  Button.ghost(
                    size: ButtonSize.sm,
                    onPressed: () => _setDepartment(department),
                    child: Text(
                      department.label,
                      style: TextStyle(
                        color: _department == department ? colors.foreground : colors.muted,
                      ),
                    ),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const ThemeToggle(),
                IconButton(
                  variant: ButtonVariant.ghost,
                  size: ButtonSize.sm,
                  semanticLabel: 'Wishlist',
                  onPressed: () => showDrawer<void>(
                    context: context,
                    builder: (drawer) => Drawer(
                      size: 520,
                      header: JadeText('Wishlist', style: drawer.text.h5),
                      body: const SingleChildScrollView(child: WishlistContents()),
                    ),
                  ),
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedFavourite),
                ),
                const CartButton(),
              ],
            ),
          ),
          Expanded(
            child: Scaffold(
              maxBodyWidth: 1280,
              scrollBody: ScrollBody(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 64),
                children: [
                  ShopView(department: _department, onDepartment: _setDepartment),
                  const SizedBox(height: 64),
                  const _Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Surface(
          color: context.colors.foreground,
          radius: RadiusToken.full,
          width: 24,
          height: 24,
          alignment: Alignment.center,
          child: HugeIcon(
            icon: HugeIcons.strokeRoundedThreadsEllipse,
            size: 14,
            color: context.colors.background,
          ),
        ),
        JadeText('loom', style: context.text.lg, weight: FontWeight.w500),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Surface(
      variant: SurfaceVariant.secondary,
      shadows: context.shadows.field,
      radius: RadiusToken.r3xl,
      padding: const EdgeInsets.all(32),
      child: Wrap(
        spacing: 48,
        runSpacing: 24,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                JadeText('Get 10% off your first order', style: context.text.lg),
                JadeText(
                  'New arrivals, restocks and the odd thoughtful email. No spam.',
                  style: context.text.sm.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 380,
            child: Row(
              spacing: 8,
              children: [
                const Expanded(child: Input(placeholder: 'you@example.com')),
                Button.primary(
                  onPressed: () => ToastManager.show(
                    context,
                    title: const Text('You’re subscribed'),
                    description: const Text('Check your inbox for your code.'),
                    color: ColorRoleToken.success,
                  ),
                  child: const Text('Subscribe'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
