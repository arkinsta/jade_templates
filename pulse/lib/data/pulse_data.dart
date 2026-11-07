import 'dart:math' as math;

import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

import 'package:pulse/models/pulse_models.dart';

abstract final class PulseData {
  static const workspace = 'Lumio Goods';
  static const userName = 'Nadia Brooks';
  static const userEmail = 'nadia@lumio.shop';
  static const userRole = 'Owner';

  static final DateTime today = DateTime(2026, 11, 6, 9, 24);

  static const products = [
    Product(
      name: 'Linen Overshirt',
      category: 'Apparel',
      price: 89,
      sold: 412,
      stock: 38,
      trend: 0.18,
    ),
    Product(
      name: 'Merino Crew Socks',
      category: 'Apparel',
      price: 18,
      sold: 1260,
      stock: 540,
      trend: 0.07,
    ),
    Product(
      name: 'Stoneware Mug Set',
      category: 'Home',
      price: 42,
      sold: 688,
      stock: 12,
      trend: 0.31,
    ),
    Product(
      name: 'Canvas Weekender',
      category: 'Bags',
      price: 148,
      sold: 196,
      stock: 64,
      trend: -0.04,
    ),
    Product(name: 'Cedar Candle', category: 'Home', price: 28, sold: 904, stock: 210, trend: 0.12),
    Product(
      name: 'Leather Card Holder',
      category: 'Accessories',
      price: 54,
      sold: 377,
      stock: 0,
      trend: -0.09,
    ),
    Product(
      name: 'Wool Throw Blanket',
      category: 'Home',
      price: 129,
      sold: 158,
      stock: 27,
      trend: 0.22,
    ),
    Product(name: 'Ripstop Tote', category: 'Bags', price: 36, sold: 521, stock: 96, trend: 0.03),
  ];

  static final customers = _buildCustomers();

  static final orders = _buildOrders();

  static const team = [
    TeamMember(name: userName, email: userEmail, role: 'Owner'),
    TeamMember(name: 'Theo Marchetti', email: 'theo@lumio.shop', role: 'Admin'),
    TeamMember(name: 'Priya Raman', email: 'priya@lumio.shop', role: 'Analyst'),
    TeamMember(name: 'Jonas Albrecht', email: 'jonas@lumio.shop', role: 'Support'),
  ];

  static const trafficSources = [
    Share('Organic search', 0.38),
    Share('Direct', 0.24),
    Share('Social', 0.19),
    Share('Email', 0.12),
    Share('Referral', 0.07),
  ];

  static const devices = [Share('Mobile', 0.62), Share('Desktop', 0.31), Share('Tablet', 0.07)];

  static const funnel = [
    Share('Sessions', 48210),
    Share('Product views', 22874),
    Share('Added to cart', 6912),
    Share('Checkout', 3540),
    Share('Purchased', 2286),
  ];

  static const topPages = [
    ('/products/linen-overshirt', 9842, 0.42),
    ('/collections/home', 7310, 0.36),
    ('/products/stoneware-mug-set', 6127, 0.31),
    ('/', 5980, 0.48),
    ('/collections/new-in', 4211, 0.39),
    ('/products/cedar-candle', 3876, 0.28),
  ];

  static List<Metric> metrics(DateRange range) {
    final scale = _scale(range);
    final revenue = series(range).fold<double>(0, (sum, point) => sum + point.value);
    final random = math.Random(range.index + 3);
    List<double> spark(double base) =>
        List.generate(12, (i) => base * (0.7 + random.nextDouble() * 0.5 + i * 0.02));
    return [
      Metric(
        label: 'Revenue',
        value: compactMoney(revenue),
        delta: 0.124,
        series: spark(10),
        icon: HugeIcons.strokeRoundedMoney03,
      ),
      Metric(
        label: 'Orders',
        value: NumberFormat.decimalPattern().format((312 * scale).round()),
        delta: 0.081,
        series: spark(8),
        icon: HugeIcons.strokeRoundedShoppingBag02,
      ),
      Metric(
        label: 'New customers',
        value: NumberFormat.decimalPattern().format((128 * scale).round()),
        delta: -0.023,
        series: spark(6),
        icon: HugeIcons.strokeRoundedUserAdd01,
      ),
      Metric(
        label: 'Conversion',
        value: '${(4.74 - range.index * 0.11).toStringAsFixed(2)}%',
        delta: 0.006,
        series: spark(4),
        icon: HugeIcons.strokeRoundedChartIncrease,
      ),
    ];
  }

  static List<SeriesPoint> series(DateRange range) {
    final random = math.Random(range.index * 11 + 1);
    final count = switch (range) {
      DateRange.week => 7,
      DateRange.month => 30,
      DateRange.quarter => 13,
      DateRange.year => 12,
    };
    final base = switch (range) {
      DateRange.week || DateRange.month => 4200.0,
      DateRange.quarter => 29000.0,
      DateRange.year => 118000.0,
    };
    return List.generate(count, (i) {
      final wave = math.sin(i / count * math.pi * 2.4) * 0.16;
      final growth = i / count * 0.22;
      final noise = random.nextDouble() * 0.18;
      final value = base * (0.82 + wave + growth + noise);
      final previous = base * (0.78 + wave * 0.6 + random.nextDouble() * 0.16);
      return SeriesPoint(_label(range, count - 1 - i), value, previous);
    });
  }

  static List<SeriesPoint> sessions(DateRange range) {
    final random = math.Random(range.index * 7 + 5);
    return [
      for (final point in series(range))
        SeriesPoint(
          point.label,
          point.value * (0.9 + random.nextDouble() * 0.3) / 3,
          point.previous * (0.85 + random.nextDouble() * 0.3) / 3,
        ),
    ];
  }

  static String money(double value, {bool cents = true}) {
    return NumberFormat.simpleCurrency(name: 'USD', decimalDigits: cents ? 2 : 0).format(value);
  }

  static String compactMoney(double value) {
    if (value == 0) return '\$0';
    return NumberFormat.compactSimpleCurrency(name: 'USD', decimalDigits: 1).format(value);
  }

  static String percent(double value, {bool signed = false}) {
    final text = '${(value.abs() * 100).toStringAsFixed(1)}%';
    if (!signed) return text;
    return '${value < 0 ? '−' : '+'}$text';
  }

  static String date(DateTime value) => DateFormat.yMMMd().format(value);

  static String relative(DateTime value) {
    final difference = today.difference(value);
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return DateFormat.MMMd().format(value);
  }

  static double _scale(DateRange range) => switch (range) {
    DateRange.week => 1,
    DateRange.month => 4.2,
    DateRange.quarter => 12.6,
    DateRange.year => 49,
  };

  static String _label(DateRange range, int ago) {
    return switch (range) {
      DateRange.week => DateFormat.E().format(today.subtract(Duration(days: ago))),
      DateRange.month => DateFormat.MMMd().format(today.subtract(Duration(days: ago))),
      DateRange.quarter => DateFormat.MMMd().format(today.subtract(Duration(days: ago * 7))),
      DateRange.year => DateFormat.MMM().format(DateTime(today.year, today.month - ago)),
    };
  }

  static List<Customer> _buildCustomers() {
    const people = [
      ('Amara Okafor', 'Lagos'),
      ('Lucas Bernard', 'Lyon'),
      ('Mei Tanaka', 'Osaka'),
      ('Diego Alvarez', 'Madrid'),
      ('Freya Lindqvist', 'Malmö'),
      ('Samuel Mensah', 'Accra'),
      ('Isla McKenzie', 'Glasgow'),
      ('Ravi Patel', 'Pune'),
      ('Chloé Martin', 'Montréal'),
      ('Noah Fischer', 'Hamburg'),
      ('Zara Haddad', 'Beirut'),
      ('Ethan Walker', 'Denver'),
      ('Sofia Rossi', 'Turin'),
      ('Kwame Asante', 'Kumasi'),
      ('Hana Kim', 'Busan'),
      ('Oliver Grant', 'Bristol'),
      ('Lina Novak', 'Ljubljana'),
      ('Mateo Silva', 'Porto'),
    ];
    final random = math.Random(42);
    return [
      for (var i = 0; i < people.length; i++)
        Customer(
          id: 'CUS-${1040 + i * 7}',
          name: people[i].$1,
          email:
              '${people[i].$1.split(' ').first.toLowerCase().replaceAll('é', 'e')}'
              '@${['mail.com', 'inbox.io', 'post.net'][i % 3]}',
          city: people[i].$2,
          orders: 1 + random.nextInt(24),
          spent: 60 + random.nextDouble() * 3200,
          joined: today.subtract(Duration(days: 20 + random.nextInt(700))),
          tier: CustomerTier.values[i % 5 == 0 ? 2 : (i % 3 == 0 ? 1 : 0)],
        ),
    ];
  }

  static List<Order> _buildOrders() {
    const channels = ['Online store', 'Instagram', 'Point of sale', 'Wholesale'];
    final random = math.Random(7);
    return List.generate(46, (i) {
      final lineCount = 1 + random.nextInt(3);
      final picked = <Product>{};
      while (picked.length < lineCount) {
        picked.add(products[random.nextInt(products.length)]);
      }
      final status = i < 4
          ? OrderStatus.pending
          : OrderStatus.values[[0, 0, 0, 2, 2, 1, 3][random.nextInt(7)]];
      return Order(
        number: '#${4821 - i}',
        customer: customers[random.nextInt(customers.length)],
        placed: today.subtract(Duration(minutes: 18 + i * 197 + random.nextInt(120))),
        lines: [
          for (final product in picked)
            OrderLine(product: product, quantity: 1 + random.nextInt(3)),
        ],
        status: status,
        channel: channels[random.nextInt(channels.length)],
      );
    });
  }
}
