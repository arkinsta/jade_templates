import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/data/loom_data.dart';
import 'package:loom/models/shop_models.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';

enum _Sort {
  featured('Featured'),
  newest('Newest'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  rating('Top rated');

  const _Sort(this.label);

  final String label;
}

class ShopView extends StatefulWidget {
  const ShopView({super.key, this.department, this.onDepartment});

  final Department? department;
  final ValueChanged<Department?>? onDepartment;

  @override
  State<ShopView> createState() => _ShopViewState();
}

class _ShopViewState extends State<ShopView> {
  Department? _department;
  _Sort _sort = _Sort.featured;
  String _query = '';

  Department? get _active => widget.onDepartment == null ? _department : widget.department;

  void _setDepartment(Department? department) {
    if (widget.onDepartment != null) {
      widget.onDepartment!(department);
    } else {
      setState(() => _department = department);
    }
  }

  List<Product> get _products {
    final query = _query.trim().toLowerCase();
    final list = LoomData.products.where((product) {
      if (_active != null && product.department != _active) return false;
      return query.isEmpty || product.name.toLowerCase().contains(query);
    }).toList();
    switch (_sort) {
      case _Sort.featured:
        break;
      case _Sort.newest:
        list.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
      case _Sort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final products = _products;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_active == null && _query.isEmpty) ...[
          _Hero(onShop: () => _setDepartment(Department.apparel)),
          const SizedBox(height: 16),
          Grid(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (department, photo) in [
                (Department.bags, '1584917865442-de89df76afd3'),
                (Department.shoes, '1560769629-975ec94e6a86'),
                (Department.beauty, '1608571423902-eed4a5ad8108'),
              ])
                Col(
                  span: 4,
                  child: _CategoryTile(
                    department: department,
                    photo: photo,
                    onTap: () => _setDepartment(department),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 40),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                JadeText(_active?.label ?? 'New this season', style: context.text.h5),
                JadeText(
                  '${products.length} ${products.length == 1 ? 'piece' : 'pieces'}',
                  style: context.text.sm.copyWith(color: colors.muted),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 220,
                  child: SearchField(
                    size: SizeToken.sm,
                    placeholder: 'Search the shop',
                    onQueryChanged: (value) => setState(() => _query = value),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 200,
                  child: Select<_Sort>(
                    size: SizeToken.sm,
                    value: _sort,
                    leading: const HugeIcon(icon: HugeIcons.strokeRoundedSorting05, size: 16),
                    items: [
                      for (final sort in _Sort.values) SelectItem(value: sort, label: sort.label),
                    ],
                    onChanged: (value) => setState(() => _sort = value ?? _sort),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final department in [null, ...Department.values])
                Chip(
                  variant: _active == department ? ChipVariant.solid : ChipVariant.secondary,
                  onPressed: () => _setDepartment(department),
                  label: Text(department?.label ?? 'All'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (products.isEmpty)
          EmptyState(
            leading: HugeIcon(
              icon: HugeIcons.strokeRoundedSearchRemove,
              size: 28,
              color: colors.muted,
            ),
            title: const Text('Nothing matches that'),
            description: const Text('Try a different word or browse all departments.'),
          )
        else
          ProductGrid(products: products),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onShop});

  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) {
    final isMobile = context.breakpoint.isMobile;
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.radii.r3xl),
      child: SizedBox(
        height: isMobile ? 380 : 440,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Photo(id: LoomData.heroPhoto, radius: RadiusToken.none, width: 1600),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [Color(0xB3000000), Color(0x00000000)],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isMobile ? 24 : 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 10,
                children: [
                  JadeText(
                    'The autumn edit',
                    style: context.text.sm.copyWith(color: const Color(0xCCFFFFFF)),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: JadeText(
                      'Soft layers for cooler days',
                      style: (isMobile ? context.text.h3 : context.text.h2).copyWith(
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: JadeText(
                      'Knits, outerwear and everyday leather, made to last more than one season.',
                      style: context.text.base.copyWith(color: const Color(0xCCFFFFFF)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Button(
                    variant: ButtonVariant.secondary,
                    onPressed: onShop,
                    trailing: const HugeIcon(icon: HugeIcons.strokeRoundedArrowRight02),
                    child: const Text('Shop apparel'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.department, required this.photo, required this.onTap});

  final Department department;
  final String photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Semantics(
          button: true,
          label: 'Shop ${department.label}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(context.radii.r2xl),
            child: SizedBox(
              height: context.breakpoint.isMobile ? 120 : 180,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Photo(id: photo, radius: RadiusToken.none, width: 700),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                        colors: [Color(0x99000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: context.breakpoint.isMobile ? 12 : 18,
                    bottom: context.breakpoint.isMobile ? 10 : 16,
                    right: context.breakpoint.isMobile ? 12 : 18,
                    child: Row(
                      children: [
                        Expanded(
                          child: JadeText(
                            department.label,
                            style: (context.breakpoint.isMobile ? context.text.sm : context.text.lg)
                                .copyWith(color: const Color(0xFFFFFFFF)),
                          ),
                        ),
                        if (!context.breakpoint.isMobile)
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedArrowRight02,
                            size: 18,
                            color: Color(0xFFFFFFFF),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
