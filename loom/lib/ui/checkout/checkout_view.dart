import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/app/shop_store.dart';
import 'package:loom/data/loom_data.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final _forms = [GlobalKey<FormState>(), GlobalKey<FormState>()];
  int _step = 0;
  String _delivery = 'standard';
  bool _placed = false;
  final _name = TextEditingController(text: 'Ama Owusu');
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _card = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _city.dispose();
    _card.dispose();
    super.dispose();
  }

  double get _deliveryFee {
    final store = ShopStore.instance;
    return _delivery == 'express' ? 15 : store.shipping;
  }

  Future<void> _next() async {
    if (_step < 2) {
      if (!(_forms[_step].currentState?.validate() ?? false)) return;
      setState(() => _step++);
      return;
    }
    LoadingScreen.show(context, message: 'Placing your order');
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    LoadingScreen.dismiss(context);
    ShopStore.instance.clear();
    setState(() => _placed = true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMobile = context.breakpoint.isMobile;
    if (_placed) {
      return Scaffold(
        appBar: const AppBar(),
        body: EmptyState(
          leading: Surface(
            color: colors.success.soft,
            radius: RadiusToken.full,
            width: 56,
            height: 56,
            alignment: Alignment.center,
            child: CheckIcon(size: 24, color: colors.success.softForeground),
          ),
          title: const Text('Order placed'),
          description: Text(
            'Thanks, ${_name.text.split(' ').first}. We’ve emailed your receipt and will let you know when it ships.',
          ),
          action: Button.primary(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('Keep shopping'),
          ),
        ),
      );
    }

    final steps = [
      FormScope(
        formKey: _forms[0],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Input(
              controller: _name,
              label: const Text('Full name'),
              validator: (value) => (value ?? '').trim().isEmpty ? 'Enter your name' : null,
            ),
            Input(
              controller: _address,
              label: const Text('Street address'),
              placeholder: '12 Ridge Road',
              validator: (value) => (value ?? '').trim().isEmpty ? 'Enter your address' : null,
            ),
            Input(
              controller: _city,
              label: const Text('City'),
              placeholder: 'Accra',
              validator: (value) => (value ?? '').trim().isEmpty ? 'Enter your city' : null,
            ),
            JadeText('Delivery', style: context.text.sm),
            for (final (value, title, detail) in [
              (
                'standard',
                'Standard',
                '3–5 days · ${ShopStore.instance.shipping == 0 ? 'Free' : LoomData.money(ShopStore.instance.shipping)}',
              ),
              ('express', 'Express', 'Next day · ${LoomData.money(15)}'),
            ])
              Radio(
                value: value,
                groupValue: _delivery,
                isCard: true,
                label: Text(title),
                description: Text(detail),
                onChanged: (value) => setState(() => _delivery = value as String),
              ),
          ],
        ),
      ),
      FormScope(
        formKey: _forms[1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Input(
              controller: _card,
              label: const Text('Card number'),
              placeholder: '4242 4242 4242 4242',
              description: const Text('This is a demo. Use any 16 digits, nothing is charged.'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
              prefix: const HugeIcon(icon: HugeIcons.strokeRoundedCreditCard, size: 16),
              validator: (value) =>
                  (value ?? '').replaceAll(' ', '').length == 16 ? null : 'Enter 16 digits',
            ),
            const Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Input(label: Text('Expiry'), placeholder: 'MM / YY'),
                ),
                Expanded(
                  child: Input(label: Text('CVC'), placeholder: '123'),
                ),
              ],
            ),
          ],
        ),
      ),
      _Review(name: _name.text, address: '${_address.text}, ${_city.text}', delivery: _delivery),
    ];

    final summary = _Summary(deliveryFee: _deliveryFee);

    return Scaffold(
      appBar: const AppBar(title: Text('Checkout')),
      maxBodyWidth: 1040,
      scrollBody: ScrollBody(
        padding: EdgeInsets.fromLTRB(isMobile ? 16 : 32, 8, isMobile ? 16 : 32, 48),
        children: [
          Stepper(
            currentStep: _step,
            onStepChanged: (step) {
              if (step < _step) setState(() => _step = step);
            },
            steps: const [
              StepperStep(title: Text('Delivery')),
              StepperStep(title: Text('Payment')),
              StepperStep(title: Text('Review')),
            ],
          ),
          const SizedBox(height: 28),
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [
              if (isMobile) steps[_step] else Expanded(flex: 3, child: steps[_step]),
              if (isMobile) summary else Expanded(flex: 2, child: summary),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            spacing: 8,
            children: [
              if (_step > 0)
                Button.ghost(onPressed: () => setState(() => _step--), child: const Text('Back')),
              const Spacer(),
              Button.primary(
                size: ButtonSize.lg,
                onPressed: _next,
                child: Text(_step == 2 ? 'Place order' : 'Continue'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.name, required this.address, required this.delivery});

  final String name;
  final String address;
  final String delivery;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final (label, value) in [
          ('Ship to', '$name\n$address'),
          ('Delivery', delivery == 'express' ? 'Express, next day' : 'Standard, 3–5 days'),
          ('Payment', 'Card ending in •••• (demo)'),
        ])
          Surface(
            variant: SurfaceVariant.secondary,
            shadows: context.shadows.field,
            radius: RadiusToken.xl,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 90,
                  child: JadeText(label, style: context.text.sm.copyWith(color: colors.muted)),
                ),
                Expanded(child: JadeText(value, style: context.text.sm)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.deliveryFee});

  final double deliveryFee;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final store = ShopStore.instance;
    return Surface(
      variant: SurfaceVariant.secondary,
      shadows: context.shadows.field,
      radius: RadiusToken.r2xl,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          JadeText('Order summary', style: context.text.sm, weight: FontWeight.w500),
          for (final line in store.cart)
            Row(
              spacing: 10,
              children: [
                SizedBox(
                  width: 44,
                  height: 54,
                  child: Photo(id: line.product.photo, radius: RadiusToken.lg, width: 160),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JadeText(line.product.name, style: context.text.sm),
                      JadeText(
                        'Qty ${line.quantity}${line.variant.isEmpty ? '' : ' · ${line.variant}'}',
                        style: context.text.xs.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                ),
                JadeText(LoomData.money(line.total), style: context.text.sm, tabularFigures: true),
              ],
            ),
          const Separator(),
          for (final (label, value) in [
            ('Subtotal', LoomData.money(store.subtotal)),
            ('Delivery', deliveryFee == 0 ? 'Free' : LoomData.money(deliveryFee)),
          ])
            Row(
              children: [
                Expanded(
                  child: JadeText(label, style: context.text.sm.copyWith(color: colors.muted)),
                ),
                JadeText(value, style: context.text.sm, tabularFigures: true),
              ],
            ),
          Row(
            children: [
              Expanded(child: JadeText('Total', style: context.text.base)),
              JadeText(
                LoomData.money(store.subtotal + deliveryFee),
                style: context.text.lg,
                tabularFigures: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
