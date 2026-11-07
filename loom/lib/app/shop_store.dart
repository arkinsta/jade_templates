import 'package:jade_ui/jade_ui.dart';

import 'package:loom/data/loom_data.dart';
import 'package:loom/models/shop_models.dart';

class ShopStore extends ChangeNotifier {
  ShopStore._();

  static final instance = ShopStore._();

  final List<CartLine> _cart = [
    CartLine(
      product: LoomData.products[5],
      quantity: 1,
      swatch: LoomData.products[5].swatches.first,
    ),
  ];
  final Set<String> _wishlist = {'serum', 'tophandle'};

  List<CartLine> get cart => List.unmodifiable(_cart);
  int get count => _cart.fold(0, (sum, line) => sum + line.quantity);
  double get subtotal => _cart.fold(0, (sum, line) => sum + line.total);
  double get shipping => subtotal == 0 || subtotal >= LoomData.freeShippingThreshold ? 0 : 8;
  double get total => subtotal + shipping;

  Set<String> get wishlist => Set.unmodifiable(_wishlist);
  bool isSaved(Product product) => _wishlist.contains(product.id);

  void toggleSaved(Product product) {
    _wishlist.contains(product.id) ? _wishlist.remove(product.id) : _wishlist.add(product.id);
    notifyListeners();
  }

  void add(Product product, {int quantity = 1, Swatch? swatch, String? size}) {
    final line = CartLine(product: product, quantity: quantity, swatch: swatch, size: size);
    final index = _cart.indexWhere((item) => item.key == line.key);
    if (index >= 0) {
      _cart[index] = _cart[index].copyWith(quantity: _cart[index].quantity + quantity);
    } else {
      _cart.add(line);
    }
    notifyListeners();
  }

  void setQuantity(CartLine line, int quantity) {
    final index = _cart.indexWhere((item) => item.key == line.key);
    if (index < 0) return;
    if (quantity <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(quantity: quantity);
    }
    notifyListeners();
  }

  void clear() {
    _cart.clear();
    notifyListeners();
  }

  @visibleForTesting
  void reset() {
    _cart
      ..clear()
      ..add(
        CartLine(
          product: LoomData.products[5],
          quantity: 1,
          swatch: LoomData.products[5].swatches.first,
        ),
      );
    _wishlist
      ..clear()
      ..addAll({'serum', 'tophandle'});
    notifyListeners();
  }
}
