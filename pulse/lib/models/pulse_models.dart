import 'package:jade_ui/jade_ui.dart';

enum OrderStatus {
  paid('Paid', ColorRoleToken.success),
  pending('Pending', ColorRoleToken.warning),
  shipped('Shipped', ColorRoleToken.accent),
  refunded('Refunded', ColorRoleToken.danger);

  const OrderStatus(this.label, this.color);

  final String label;
  final ColorRoleToken color;
}

enum CustomerTier {
  standard('Standard'),
  plus('Plus'),
  vip('VIP');

  const CustomerTier(this.label);

  final String label;
}

enum DateRange {
  week('7 days', '7D'),
  month('30 days', '30D'),
  quarter('90 days', '90D'),
  year('12 months', '12M');

  const DateRange(this.label, this.short);

  final String label;
  final String short;
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    required this.orders,
    required this.spent,
    required this.joined,
    required this.tier,
  });

  final String id;
  final String name;
  final String email;
  final String city;
  final int orders;
  final double spent;
  final DateTime joined;
  final CustomerTier tier;
}

class Product {
  const Product({
    required this.name,
    required this.category,
    required this.price,
    required this.sold,
    required this.stock,
    required this.trend,
  });

  final String name;
  final String category;
  final double price;
  final int sold;
  final int stock;
  final double trend;

  double get revenue => price * sold;
}

class OrderLine {
  const OrderLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;
}

class Order {
  const Order({
    required this.number,
    required this.customer,
    required this.placed,
    required this.lines,
    required this.status,
    required this.channel,
  });

  final String number;
  final Customer customer;
  final DateTime placed;
  final List<OrderLine> lines;
  final OrderStatus status;
  final String channel;

  int get items => lines.fold(0, (sum, line) => sum + line.quantity);

  String get itemsLabel => '$items ${items == 1 ? 'item' : 'items'}';

  double get subtotal => lines.fold(0, (sum, line) => sum + line.total);

  double get shipping => subtotal >= 150 ? 0 : 9;

  double get tax => subtotal * 0.08;

  double get total => subtotal + shipping + tax;

  Order copyWith({OrderStatus? status}) {
    return Order(
      number: number,
      customer: customer,
      placed: placed,
      lines: lines,
      status: status ?? this.status,
      channel: channel,
    );
  }
}

class Metric {
  const Metric({
    required this.label,
    required this.value,
    required this.delta,
    required this.series,
    required this.icon,
  });

  final String label;
  final String value;
  final double delta;
  final List<double> series;
  final List<List<dynamic>> icon;
}

class SeriesPoint {
  const SeriesPoint(this.label, this.value, [this.previous = 0]);

  final String label;
  final double value;
  final double previous;
}

class Share {
  const Share(this.label, this.value);

  final String label;
  final double value;
}

class TeamMember {
  const TeamMember({required this.name, required this.email, required this.role});

  final String name;
  final String email;
  final String role;
}
