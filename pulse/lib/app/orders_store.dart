import 'package:jade_ui/jade_ui.dart';

import 'package:pulse/data/pulse_data.dart';
import 'package:pulse/models/pulse_models.dart';

class OrdersStore extends ChangeNotifier {
  OrdersStore._();

  static final instance = OrdersStore._();

  final List<Order> _orders = List.of(PulseData.orders);

  List<Order> get orders => List.unmodifiable(_orders);

  int get pendingCount => _orders.where((order) => order.status == OrderStatus.pending).length;

  void updateStatus(Set<String> numbers, OrderStatus status) {
    var changed = false;
    for (var i = 0; i < _orders.length; i++) {
      if (numbers.contains(_orders[i].number) && _orders[i].status != status) {
        _orders[i] = _orders[i].copyWith(status: status);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  List<Order> forCustomer(Customer customer) {
    return _orders.where((order) => order.customer.id == customer.id).toList();
  }
}
