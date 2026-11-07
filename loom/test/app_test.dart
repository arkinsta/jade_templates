import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:loom/app/shop_store.dart';
import 'package:loom/data/loom_data.dart';
import 'package:loom/main.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(ShopStore.instance.reset);

  test('the bag merges variants and works out delivery', () {
    final store = ShopStore.instance;
    final jacket = LoomData.products.first;
    store.add(jacket, swatch: jacket.swatches.first, size: 'M');
    store.add(jacket, swatch: jacket.swatches.first, size: 'M');
    expect(store.cart.where((line) => line.product == jacket).single.quantity, 2);
    expect(store.shipping, 0);
    store.clear();
    expect(store.count, 0);
  });

  for (final (name, size) in [
    ('desktop', const Size(1440, 900)),
    ('phone', const Size(390, 844)),
  ]) {
    testWidgets('the shop builds on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const LoomApp());
      await _settle(tester);
      expect(find.byType(ProductCard), findsWidgets);
      expect(find.text('Soft layers for cooler days'), findsOneWidget);
    });
  }
}
