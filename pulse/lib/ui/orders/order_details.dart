import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:pulse/app/orders_store.dart';
import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';
import 'package:pulse/ui/widgets/panel.dart';

Future<void> showOrderDetails(BuildContext context, Order order) {
  if (context.breakpoint.isMobile) {
    return showBottomSheet<void>(
      context: context,
      builder: (sheet) => BottomSheet(
        title: Text('Order ${order.number}'),
        body: SingleChildScrollView(child: _OrderDetails(number: order.number)),
      ),
    );
  }
  return showDrawer<void>(
    context: context,
    builder: (drawer) => Drawer(
      size: 440,
      header: JadeText('Order ${order.number}', style: drawer.text.h5),
      body: SingleChildScrollView(child: _OrderDetails(number: order.number)),
    ),
  );
}

class _OrderDetails extends StatelessWidget {
  const _OrderDetails({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: OrdersStore.instance,
      builder: (context, _) {
        final order = OrdersStore.instance.orders.firstWhere((order) => order.number == number);
        final rows = [
          ('Subtotal', PulseData.money(order.subtotal)),
          ('Shipping', order.shipping == 0 ? 'Free' : PulseData.money(order.shipping)),
          ('Tax', PulseData.money(order.tax)),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            Row(
              spacing: 8,
              children: [
                StatusChip(status: order.status),
                Expanded(
                  child: JadeText(
                    '${PulseData.date(order.placed)} · ${order.channel}',
                    style: context.text.sm.copyWith(color: colors.muted),
                  ),
                ),
              ],
            ),
            Surface(
              variant: SurfaceVariant.secondary,
              radius: RadiusToken.r2xl,
              padding: const EdgeInsets.all(14),
              child: User(
                avatarName: order.customer.name,
                name: Text(order.customer.name),
                description: Text('${order.customer.email} · ${order.customer.city}'),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                JadeText('Items', style: context.text.sm, weight: FontWeight.w500),
                for (final line in order.lines)
                  Row(
                    spacing: 12,
                    children: [
                      Surface(
                        variant: SurfaceVariant.secondary,
                        radius: RadiusToken.lg,
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedPackage,
                          size: 18,
                          color: colors.muted,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            JadeText(line.product.name, style: context.text.sm),
                            JadeText(
                              '${line.quantity} × ${PulseData.money(line.product.price)}',
                              style: context.text.xs.copyWith(color: colors.muted),
                            ),
                          ],
                        ),
                      ),
                      JadeText(
                        PulseData.money(line.total),
                        style: context.text.sm,
                        tabularFigures: true,
                      ),
                    ],
                  ),
                const Separator(),
                for (final (label, value) in rows)
                  Row(
                    children: [
                      Expanded(
                        child: JadeText(
                          label,
                          style: context.text.sm.copyWith(color: colors.muted),
                        ),
                      ),
                      JadeText(value, style: context.text.sm, tabularFigures: true),
                    ],
                  ),
                Row(
                  children: [
                    Expanded(child: JadeText('Total', style: context.text.sm)),
                    JadeText(
                      PulseData.money(order.total),
                      style: context.text.base,
                      tabularFigures: true,
                    ),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                JadeText('Activity', style: context.text.sm, weight: FontWeight.w500),
                Timeline(
                  dense: true,
                  items: [
                    if (order.status == OrderStatus.refunded)
                      TimelineItem(
                        color: ColorRoleToken.danger,
                        isCurrent: true,
                        child: _event(
                          context,
                          'Refund issued',
                          order.placed.add(const Duration(days: 2)),
                        ),
                      ),
                    if (order.status == OrderStatus.shipped)
                      TimelineItem(
                        color: ColorRoleToken.accent,
                        isCurrent: true,
                        child: _event(
                          context,
                          'Shipped via Parcelway',
                          order.placed.add(const Duration(hours: 20)),
                        ),
                      ),
                    TimelineItem(
                      color: order.status == OrderStatus.pending
                          ? ColorRoleToken.warning
                          : ColorRoleToken.success,
                      isCurrent:
                          order.status == OrderStatus.pending || order.status == OrderStatus.paid,
                      child: _event(
                        context,
                        order.status == OrderStatus.pending
                            ? 'Awaiting payment'
                            : 'Payment captured',
                        order.placed.add(const Duration(minutes: 2)),
                      ),
                    ),
                    TimelineItem(child: _event(context, 'Order placed', order.placed)),
                  ],
                ),
              ],
            ),
            Row(
              spacing: 8,
              children: [
                if (order.status == OrderStatus.pending || order.status == OrderStatus.paid)
                  Expanded(
                    child: Button.primary(
                      fullWidth: true,
                      onPressed: () {
                        OrdersStore.instance.updateStatus({order.number}, OrderStatus.shipped);
                        ToastManager.show(
                          context,
                          title: Text('Order ${order.number} marked as shipped'),
                          color: ColorRoleToken.success,
                        );
                      },
                      child: const Text('Mark as shipped'),
                    ),
                  ),
                if (order.status != OrderStatus.refunded)
                  Expanded(
                    child: Button.dangerSoft(
                      fullWidth: true,
                      onPressed: () => _confirmRefund(context, order),
                      child: const Text('Refund'),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _event(BuildContext context, String title, DateTime time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JadeText(title, style: context.text.sm),
        JadeText(
          PulseData.relative(time),
          style: context.text.xs.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }

  Future<void> _confirmRefund(BuildContext context, Order order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => Dialog(
        status: DialogStatus.danger,
        icon: const HugeIcon(icon: HugeIcons.strokeRoundedRotateLeft01),
        title: Text('Refund ${PulseData.money(order.total)}?'),
        body: Text(
          '${order.customer.name} gets the full amount back on their original payment method.',
        ),
        footer: DialogActions(
          children: [
            Button.ghost(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            Button.danger(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Refund'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    OrdersStore.instance.updateStatus({order.number}, OrderStatus.refunded);
    ToastManager.show(context, title: Text('Refunded order ${order.number}'));
  }
}
