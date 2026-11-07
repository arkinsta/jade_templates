import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:pulse/app/orders_store.dart';
import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';
import 'package:pulse/ui/orders/order_details.dart';
import 'package:pulse/ui/widgets/page_frame.dart';
import 'package:pulse/ui/widgets/panel.dart';

enum _Sort { name, orders, spent, joined }

class CustomersView extends StatefulWidget {
  const CustomersView({super.key});

  @override
  State<CustomersView> createState() => _CustomersViewState();
}

class _CustomersViewState extends State<CustomersView> {
  String _query = '';
  CustomerTier? _tier;
  _Sort _sort = _Sort.spent;
  bool _ascending = false;
  final List<Customer> _customers = List.of(PulseData.customers);

  List<Customer> get _visible {
    final query = _query.trim().toLowerCase();
    return _customers.where((customer) {
      if (_tier != null && customer.tier != _tier) return false;
      return query.isEmpty ||
          customer.name.toLowerCase().contains(query) ||
          customer.email.toLowerCase().contains(query) ||
          customer.city.toLowerCase().contains(query);
    }).toList()..sort((a, b) => _ascending ? _compare(a, b) : _compare(b, a));
  }

  int _compare(Customer a, Customer b) {
    return switch (_sort) {
      _Sort.name => a.name.compareTo(b.name),
      _Sort.orders => a.orders.compareTo(b.orders),
      _Sort.spent => a.spent.compareTo(b.spent),
      _Sort.joined => a.joined.compareTo(b.joined),
    };
  }

  Future<void> _add() async {
    final customer = await showDialog<Customer>(
      context: context,
      builder: (context) => const _NewCustomerDialog(),
    );
    if (customer == null || !mounted) return;
    setState(() => _customers.insert(0, customer));
    ToastManager.show(
      context,
      title: Text('${customer.name} added'),
      color: ColorRoleToken.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    final visible = _visible;
    final lifetime = _customers.fold<double>(0, (sum, customer) => sum + customer.spent);
    final stats = [
      ('Total customers', '${_customers.length}', HugeIcons.strokeRoundedUserGroup),
      ('Lifetime value', PulseData.compactMoney(lifetime), HugeIcons.strokeRoundedMoney03),
      (
        'Avg. order value',
        PulseData.money(lifetime / _customers.fold<int>(0, (sum, c) => sum + c.orders)),
        HugeIcons.strokeRoundedShoppingBasket01,
      ),
      ('Repeat rate', '64.2%', HugeIcons.strokeRoundedRepeat),
    ];

    return PageFrame(
      title: 'Customers',
      subtitle: 'Everyone who has bought from ${PulseData.workspace}.',
      actions: [
        Button.primary(
          size: ButtonSize.sm,
          onPressed: _add,
          leading: const HugeIcon(icon: HugeIcons.strokeRoundedUserAdd01),
          child: const Text('Add customer'),
        ),
      ],
      children: [
        Grid(
          children: [
            for (final (label, value, icon) in stats)
              Col(
                span: 6,
                lg: 3,
                child: Surface(
                  color: panelColor(context),
                  radius: RadiusToken.r2xl,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: 12,
                    children: [
                      Surface(
                        color: colors.accent.soft,
                        radius: RadiusToken.xl,
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        child: HugeIcon(icon: icon, size: 18, color: colors.accent.softForeground),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            JadeText(
                              label,
                              style: context.text.xs.copyWith(color: colors.muted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            JadeText(value, style: context.text.lg, tabularFigures: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 300,
              child: SearchField(
                size: SizeToken.sm,
                placeholder: 'Search name, email or city',
                onQueryChanged: (query) => setState(() => _query = query),
              ),
            ),
            ToggleButtonGroup(
              size: ButtonSize.sm,
              selectedValue: _tier?.name ?? 'all',
              onChanged: (value) => setState(
                () => _tier = CustomerTier.values.where((tier) => tier.name == value).firstOrNull,
              ),
              children: [
                const ToggleButton(value: 'all', child: Text('All')),
                for (final tier in CustomerTier.values)
                  ToggleButton(value: tier.name, child: Text(tier.label)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty)
          EmptyState(
            leading: HugeIcon(
              icon: HugeIcons.strokeRoundedUserSearch01,
              size: 32,
              color: colors.muted,
            ),
            title: const Text('No customers found'),
            description: const Text('Try another name, email or city.'),
          )
        else if (isMobile)
          Surface(
            color: colors.surface,
            radius: RadiusToken.r2xl,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final (i, customer) in visible.indexed) ...[
                  if (i > 0) const Separator(indent: 44),
                  ListTile(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    leading: Avatar(name: customer.name, size: SizeToken.sm),
                    title: Text(customer.name),
                    subtitle: Text('${customer.city} · ${customer.orders} orders'),
                    trailing: JadeText(
                      PulseData.money(customer.spent, cents: false),
                      style: context.text.sm,
                      tabularFigures: true,
                    ),
                    onTap: () => _showCustomer(context, customer),
                  ),
                ],
              ],
            ),
          )
        else
          _table(visible),
      ],
    );
  }

  Widget _table(List<Customer> customers) {
    final colors = context.colors;
    TableColumn sortable(String title, _Sort sort, {double? width}) => TableColumn(
      title: Text(title),
      width: width,
      sortable: true,
      isSorted: _sort == sort,
      isAscending: _ascending,
      onSort: () => setState(() {
        _ascending = _sort == sort ? !_ascending : sort == _Sort.name;
        _sort = sort;
      }),
    );
    return AppTable(
      cellPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      columns: [
        sortable('Customer', _Sort.name),
        const TableColumn(title: Text('City'), width: 140),
        const TableColumn(title: Text('Tier'), width: 100),
        sortable('Orders', _Sort.orders, width: 100),
        sortable('Spent', _Sort.spent, width: 120),
        sortable('Customer since', _Sort.joined, width: 150),
      ],
      rows: [
        for (final customer in customers)
          TableRowData(
            onTap: () => _showCustomer(context, customer),
            cells: [
              Row(
                spacing: 10,
                children: [
                  Avatar(name: customer.name, size: SizeToken.xs),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JadeText(customer.name, style: context.text.sm, maxLines: 1),
                        JadeText(
                          customer.email,
                          style: context.text.xs.copyWith(color: colors.muted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              JadeText(customer.city, style: context.text.sm.copyWith(color: colors.muted)),
              Align(
                alignment: Alignment.centerLeft,
                child: customer.tier == CustomerTier.standard
                    ? JadeText(
                        customer.tier.label,
                        style: context.text.sm.copyWith(color: colors.muted),
                      )
                    : Chip(
                        size: SizeToken.sm,
                        color: ColorRoleToken.accent,
                        variant: customer.tier == CustomerTier.vip
                            ? ChipVariant.solid
                            : ChipVariant.soft,
                        label: Text(customer.tier.label),
                      ),
              ),
              JadeText('${customer.orders}', style: context.text.sm, tabularFigures: true),
              JadeText(
                PulseData.money(customer.spent),
                style: context.text.sm,
                tabularFigures: true,
              ),
              JadeText(
                PulseData.date(customer.joined),
                style: context.text.sm.copyWith(color: colors.muted),
              ),
            ],
          ),
      ],
    );
  }
}

Future<void> _showCustomer(BuildContext context, Customer customer) {
  Widget body(BuildContext context) {
    final colors = context.colors;
    final orders = OrdersStore.instance.forCustomer(customer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        Row(
          spacing: 14,
          children: [
            Avatar(name: customer.name, size: SizeToken.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  JadeText(customer.name, style: context.text.lg, weight: FontWeight.w500),
                  JadeText(
                    '${customer.city} · Customer since ${PulseData.date(customer.joined)}',
                    style: context.text.xs.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            for (final (label, value) in [
              ('Orders', '${customer.orders}'),
              ('Spent', PulseData.money(customer.spent, cents: false)),
              ('Tier', customer.tier.label),
            ])
              Expanded(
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
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Button.secondary(
                fullWidth: true,
                onPressed: () =>
                    ToastManager.show(context, title: Text('Email drafted to ${customer.name}')),
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedMail01),
                child: const Text('Email'),
              ),
            ),
            Expanded(
              child: Button.secondary(
                fullWidth: true,
                onPressed: () =>
                    ToastManager.show(context, title: const Text('Discount code sent')),
                leading: const HugeIcon(icon: HugeIcons.strokeRoundedDiscountTag01),
                child: const Text('Send discount'),
              ),
            ),
          ],
        ),
        JadeText('Recent orders', style: context.text.sm, weight: FontWeight.w500),
        if (orders.isEmpty)
          JadeText(
            'No orders in this period.',
            style: context.text.sm.copyWith(color: colors.muted),
          )
        else
          for (final order in orders.take(6))
            ListTile(
              padding: const EdgeInsets.symmetric(vertical: 6),
              title: Text('${order.number} · ${order.itemsLabel}'),
              subtitle: Text(PulseData.date(order.placed)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  StatusChip(status: order.status),
                  JadeText(
                    PulseData.money(order.total),
                    style: context.text.sm,
                    tabularFigures: true,
                  ),
                ],
              ),
              onTap: () => showOrderDetails(context, order),
            ),
      ],
    );
  }

  if (context.breakpoint.isMobile) {
    return showBottomSheet<void>(
      context: context,
      builder: (sheet) => BottomSheet(body: SingleChildScrollView(child: body(sheet))),
    );
  }
  return showDrawer<void>(
    context: context,
    builder: (drawer) => Drawer(size: 440, body: SingleChildScrollView(child: body(drawer))),
  );
}

class _NewCustomerDialog extends StatefulWidget {
  const _NewCustomerDialog();

  @override
  State<_NewCustomerDialog> createState() => _NewCustomerDialogState();
}

class _NewCustomerDialogState extends State<_NewCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _city = TextEditingController();
  CustomerTier _tier = CustomerTier.standard;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _city.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      Customer(
        id: 'CUS-${DateTime.now().millisecondsSinceEpoch % 10000}',
        name: _name.text.trim(),
        email: _email.text.trim(),
        city: _city.text.trim().isEmpty ? '—' : _city.text.trim(),
        orders: 0,
        spent: 0,
        joined: PulseData.today,
        tier: _tier,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      title: const Text('Add customer'),
      body: FormScope(
        formKey: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Input(
              controller: _name,
              autofocus: true,
              label: const Text('Full name'),
              placeholder: 'Jordan Lee',
              validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a name' : null,
            ),
            Input(
              controller: _email,
              label: const Text('Email'),
              placeholder: 'jordan@example.com',
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return 'Enter an email';
                final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
                return valid ? null : 'Enter a valid email';
              },
            ),
            Input(controller: _city, label: const Text('City'), placeholder: 'Optional'),
            Select<CustomerTier>(
              label: const Text('Tier'),
              value: _tier,
              items: [
                for (final tier in CustomerTier.values) SelectItem(value: tier, label: tier.label),
              ],
              onChanged: (value) => setState(() => _tier = value ?? CustomerTier.standard),
            ),
          ],
        ),
      ),
      footer: DialogActions(
        children: [
          Button.ghost(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          Button.primary(onPressed: _save, child: const Text('Add customer')),
        ],
      ),
    );
  }
}
