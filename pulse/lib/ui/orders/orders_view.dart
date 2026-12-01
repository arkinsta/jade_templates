import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:pulse/app/orders_store.dart';
import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';
import 'package:pulse/ui/orders/order_details.dart';
import 'package:pulse/ui/widgets/page_frame.dart';
import 'package:pulse/ui/widgets/panel.dart';

enum _Sort { date, total, customer }

class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  static const _pageSize = 10;
  static const _channels = [
    'All channels',
    'Online store',
    'Instagram',
    'Point of sale',
    'Wholesale',
  ];

  OrderStatus? _status;
  String _query = '';
  String _channel = _channels.first;
  _Sort _sort = _Sort.date;
  bool _ascending = false;
  int _page = 1;
  final Set<String> _selected = {};

  List<Order> _filter(List<Order> orders) {
    final query = _query.trim().toLowerCase();
    final result = orders.where((order) {
      if (_status != null && order.status != _status) return false;
      if (_channel != _channels.first && order.channel != _channel) return false;
      if (query.isEmpty) return true;
      return order.number.toLowerCase().contains(query) ||
          order.customer.name.toLowerCase().contains(query) ||
          order.customer.email.toLowerCase().contains(query);
    }).toList();
    int compare(Order a, Order b) => switch (_sort) {
      _Sort.date => a.placed.compareTo(b.placed),
      _Sort.total => a.total.compareTo(b.total),
      _Sort.customer => a.customer.name.compareTo(b.customer.name),
    };
    result.sort((a, b) => _ascending ? compare(a, b) : compare(b, a));
    return result;
  }

  void _sortBy(_Sort sort) {
    setState(() {
      _ascending = _sort == sort ? !_ascending : sort == _Sort.customer;
      _sort = sort;
    });
  }

  void _bulk(OrderStatus status) {
    final count = _selected.length;
    OrdersStore.instance.updateStatus(_selected, status);
    setState(_selected.clear);
    ToastManager.show(
      context,
      title: Text('$count ${count == 1 ? 'order' : 'orders'} marked ${status.label.toLowerCase()}'),
      color: ColorRoleToken.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.breakpoint.isMobile;
    return ListenableBuilder(
      listenable: OrdersStore.instance,
      builder: (context, _) {
        final all = OrdersStore.instance.orders;
        final filtered = _filter(all);
        final pages = (filtered.length / _pageSize).ceil().clamp(1, 999);
        final page = _page.clamp(1, pages);
        final visible = filtered.skip((page - 1) * _pageSize).take(_pageSize).toList();
        int count(OrderStatus? status) =>
            status == null ? all.length : all.where((order) => order.status == status).length;

        return PageFrame(
          title: 'Orders',
          subtitle: '${all.length} orders · ${OrdersStore.instance.pendingCount} awaiting payment',
          actions: [
            Button.secondary(
              size: ButtonSize.sm,
              onPressed: () => ToastManager.show(context, title: const Text('Export started')),
              leading: const HugeIcon(icon: HugeIcons.strokeRoundedDownload04),
              child: const Text('Export'),
            ),
            Button.primary(
              size: ButtonSize.sm,
              onPressed: () => ToastManager.show(
                context,
                title: const Text('Draft order created'),
                description: const Text('Add products and a customer to finish it.'),
              ),
              leading: const PlusIcon(),
              child: const Text('Create order'),
            ),
          ],
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Tabs(
                variant: TabsVariant.secondary,
                selectedIndex: _status == null ? 0 : _status!.index + 1,
                onChanged: (index) => setState(() {
                  _status = index == 0 ? null : OrderStatus.values[index - 1];
                  _page = 1;
                  _selected.clear();
                }),
                tabs: [
                  for (final status in [null, ...OrderStatus.values])
                    Tab(
                      label: Text(status?.label ?? 'All'),
                      trailing: JadeText(
                        '${count(status)}',
                        style: context.text.xs.copyWith(color: context.colors.muted),
                        tabularFigures: true,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 300,
                  child: SearchField(
                    size: SizeToken.sm,
                    placeholder: 'Search by order, name or email',
                    onQueryChanged: (query) => setState(() {
                      _query = query;
                      _page = 1;
                    }),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 180,
                  child: Select<String>(
                    size: SizeToken.sm,
                    value: _channel,
                    items: [
                      for (final channel in _channels) SelectItem(value: channel, label: channel),
                    ],
                    onChanged: (value) => setState(() {
                      _channel = value ?? _channels.first;
                      _page = 1;
                    }),
                  ),
                ),
                if (_selected.isNotEmpty)
                  Surface(
                    variant: SurfaceVariant.secondary,
                    radius: RadiusToken.full,
                    padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        JadeText('${_selected.length} selected', style: context.text.sm),
                        Button.ghost(
                          size: ButtonSize.sm,
                          onPressed: () => _bulk(OrderStatus.shipped),
                          child: const Text('Mark shipped'),
                        ),
                        Button.ghost(
                          size: ButtonSize.sm,
                          onPressed: () => _bulk(OrderStatus.paid),
                          child: const Text('Mark paid'),
                        ),
                        IconButton(
                          variant: ButtonVariant.ghost,
                          size: ButtonSize.sm,
                          semanticLabel: 'Clear selection',
                          onPressed: () => setState(_selected.clear),
                          icon: const CloseIcon(),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              EmptyState(
                leading: HugeIcon(
                  icon: HugeIcons.strokeRoundedSearchRemove,
                  size: 32,
                  color: context.colors.muted,
                ),
                title: const Text('No orders match'),
                description: const Text('Try a different search or clear the filters.'),
                action: Button.secondary(
                  onPressed: () => setState(() {
                    _status = null;
                    _channel = _channels.first;
                    _query = '';
                  }),
                  child: const Text('Clear filters'),
                ),
              )
            else if (isMobile)
              _mobileList(visible)
            else
              _table(visible),
            if (filtered.isNotEmpty) ...[
              const SizedBox(height: 16),
              Pagination(
                total: pages,
                page: page,
                onChanged: (value) => setState(() => _page = value),
                summary: Text(
                  'Showing ${(page - 1) * _pageSize + 1}–${(page - 1) * _pageSize + visible.length} of ${filtered.length}',
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _mobileList(List<Order> orders) {
    return Surface(
      color: context.colors.surface,
      radius: RadiusToken.r2xl,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          for (final (i, order) in orders.indexed) ...[
            if (i > 0) const Separator(indent: 44),
            ListTile(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              leading: Avatar(name: order.customer.name, size: SizeToken.sm),
              title: Text(order.customer.name),
              subtitle: Text(
                '${order.number} · ${order.itemsLabel} · ${PulseData.relative(order.placed)}',
              ),
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  JadeText(
                    PulseData.money(order.total),
                    style: context.text.sm,
                    tabularFigures: true,
                  ),
                  StatusChip(status: order.status),
                ],
              ),
              onTap: () => showOrderDetails(context, order),
            ),
          ],
        ],
      ),
    );
  }

  Widget _table(List<Order> orders) {
    final colors = context.colors;
    final allSelected =
        orders.isNotEmpty && orders.every((order) => _selected.contains(order.number));
    final someSelected = orders.any((order) => _selected.contains(order.number));
    TableColumn sortable(String title, _Sort sort, {double? width}) => TableColumn(
      title: Text(title),
      width: width,
      sortable: true,
      isSorted: _sort == sort,
      isAscending: _ascending,
      onSort: () => _sortBy(sort),
    );
    return AppTable(
      cellPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      columns: [
        TableColumn(
          width: 48,
          title: Checkbox(
            isSelected: allSelected,
            isIndeterminate: someSelected && !allSelected,
            onChanged: (value) => setState(() {
              for (final order in orders) {
                value ? _selected.add(order.number) : _selected.remove(order.number);
              }
            }),
          ),
        ),
        const TableColumn(title: Text('Order'), width: 96),
        sortable('Customer', _Sort.customer),
        const TableColumn(title: Text('Channel')),
        const TableColumn(title: Text('Status'), width: 124),
        sortable('Date', _Sort.date, width: 132),
        const TableColumn(title: Text('Items'), width: 72),
        sortable('Total', _Sort.total, width: 116),
        const TableColumn(title: SizedBox.shrink(), width: 56),
      ],
      rows: [
        for (final order in orders)
          TableRowData(
            isSelected: _selected.contains(order.number),
            onTap: () => showOrderDetails(context, order),
            cells: [
              Align(
                alignment: Alignment.centerLeft,
                child: Checkbox(
                  isSelected: _selected.contains(order.number),
                  onChanged: (value) => setState(
                    () => value ? _selected.add(order.number) : _selected.remove(order.number),
                  ),
                ),
              ),
              JadeText(order.number, style: context.text.sm),
              Row(
                spacing: 10,
                children: [
                  Avatar(name: order.customer.name, size: SizeToken.xs),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JadeText(order.customer.name, style: context.text.sm, maxLines: 1),
                        JadeText(
                          order.customer.email,
                          style: context.text.xs.copyWith(color: colors.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              JadeText(order.channel, style: context.text.sm.copyWith(color: colors.muted)),
              Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(status: order.status),
              ),
              JadeText(
                PulseData.relative(order.placed),
                style: context.text.sm.copyWith(color: colors.muted),
              ),
              JadeText('${order.items}', style: context.text.sm, tabularFigures: true),
              JadeText(PulseData.money(order.total), style: context.text.sm, tabularFigures: true),
              Dropdown(
                placement: PlacementToken.bottomRight,
                trigger: IconButton(
                  variant: ButtonVariant.ghost,
                  size: ButtonSize.sm,
                  semanticLabel: 'Order actions',
                  onPressed: null,
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedMoreHorizontal),
                ),
                items: [
                  DropdownItem(
                    label: const Text('View details'),
                    onTap: () => showOrderDetails(context, order),
                  ),
                  DropdownItem(
                    label: const Text('Mark as shipped'),
                    disabled:
                        order.status == OrderStatus.shipped || order.status == OrderStatus.refunded,
                    onTap: () =>
                        OrdersStore.instance.updateStatus({order.number}, OrderStatus.shipped),
                  ),
                  DropdownItem(
                    label: const Text('Copy order number'),
                    onTap: () => ToastManager.show(context, title: Text('Copied ${order.number}')),
                  ),
                  const DropdownSeparator(),
                  DropdownItem(
                    label: const Text('Refund'),
                    variant: DropdownItemVariant.danger,
                    disabled: order.status == OrderStatus.refunded,
                    onTap: () => showOrderDetails(context, order),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
