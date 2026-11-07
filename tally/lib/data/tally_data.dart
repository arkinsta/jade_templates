import 'dart:math' as math;

import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';

import 'package:tally/models/finance_models.dart';

enum Range {
  week('1W'),
  month('1M'),
  quarter('3M'),
  year('1Y');

  const Range(this.label);

  final String label;
}

abstract final class TallyData {
  static const userName = 'Amina Diallo';
  static const userEmail = 'amina@tally.money';

  static final DateTime today = DateTime(2026, 11, 6, 15, 10);

  static const accounts = [
    Account(
      id: 'checking',
      name: 'Everyday',
      kind: 'Checking',
      number: '•• 4821',
      balance: 6248.32,
      change: 0.024,
      trend: [5.6, 5.9, 5.7, 6.1, 5.8, 6.0, 6.4, 6.2],
      icon: HugeIcons.strokeRoundedWallet01,
    ),
    Account(
      id: 'savings',
      name: 'Rainy day',
      kind: 'Savings',
      number: '•• 1907',
      balance: 18420.00,
      change: 0.011,
      trend: [17.2, 17.4, 17.5, 17.8, 17.9, 18.1, 18.3, 18.4],
      icon: HugeIcons.strokeRoundedPiggyBank,
    ),
    Account(
      id: 'invest',
      name: 'Long term',
      kind: 'Investments',
      number: '•• 3350',
      balance: 42785.15,
      change: 0.047,
      trend: [39.1, 40.2, 39.6, 41.0, 40.4, 41.8, 42.3, 42.8],
      icon: HugeIcons.strokeRoundedChartLineData01,
    ),
    Account(
      id: 'credit',
      name: 'Travel card',
      kind: 'Credit',
      number: '•• 6612',
      balance: -1284.60,
      change: -0.032,
      trend: [0.8, 0.9, 1.1, 1.0, 1.2, 1.4, 1.3, 1.28],
      icon: HugeIcons.strokeRoundedCreditCard,
    ),
  ];

  static final transactions = _buildTransactions();

  static const budgets = [
    Budget(category: Category.groceries, limit: 600),
    Budget(category: Category.dining, limit: 300),
    Budget(category: Category.transport, limit: 180),
    Budget(category: Category.shopping, limit: 400),
    Budget(category: Category.subscriptions, limit: 80),
    Budget(category: Category.home, limit: 2000),
  ];

  static const cards = [
    PaymentCard(
      id: 'c1',
      name: 'Everyday debit',
      last4: '4821',
      expiry: '09/29',
      limit: 2500,
      spent: 1186,
    ),
    PaymentCard(
      id: 'c2',
      name: 'Travel credit',
      last4: '6612',
      expiry: '03/28',
      limit: 6000,
      spent: 1284.6,
    ),
    PaymentCard(
      id: 'c3',
      name: 'Online only',
      last4: '0937',
      expiry: '11/27',
      limit: 400,
      spent: 64.99,
      contactless: false,
    ),
  ];

  static const payees = [
    'Kwame Asante',
    'Lena Vogel',
    'Rent · Brookside Lettings',
    'Hana Sato',
    'Diego Ramos',
  ];

  static double get netWorth => accounts.fold(0, (sum, account) => sum + account.balance);

  static List<SeriesPoint> history(Range range, double end) {
    final count = switch (range) {
      Range.week => 7,
      Range.month => 30,
      Range.quarter => 13,
      Range.year => 12,
    };
    final random = math.Random(range.index + 21);
    final points = <SeriesPoint>[];
    var value = end * (1 - 0.06 - range.index * 0.03);
    for (var i = 0; i < count; i++) {
      final ago = count - 1 - i;
      final label = switch (range) {
        Range.week => DateFormat.E().format(today.subtract(Duration(days: ago))),
        Range.month => DateFormat.MMMd().format(today.subtract(Duration(days: ago))),
        Range.quarter => DateFormat.MMMd().format(today.subtract(Duration(days: ago * 7))),
        Range.year => DateFormat.MMM().format(DateTime(today.year, today.month - ago)),
      };
      points.add(SeriesPoint(label, i == count - 1 ? end : value));
      value += (end - value) / (count - i) + (random.nextDouble() - 0.45) * end * 0.012;
    }
    return points;
  }

  static String money(double value, {bool signed = false, bool cents = true}) {
    final text = NumberFormat.simpleCurrency(
      name: 'USD',
      decimalDigits: cents ? 2 : 0,
    ).format(value.abs());
    if (signed) return '${value < 0 ? '−' : '+'}$text';
    return value < 0 ? '−$text' : text;
  }

  static String compact(double value) =>
      NumberFormat.compactSimpleCurrency(name: 'USD', decimalDigits: 1).format(value);

  static String percent(double value) => '${(value.abs() * 100).toStringAsFixed(1)}%';

  static String date(DateTime value) {
    final days = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime(value.year, value.month, value.day)).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return DateFormat.MMMd().format(value);
  }

  static String dateTime(DateTime value) =>
      DateFormat('MMM d, y · h:mm a').format(value).replaceAll(' ', ' ');

  static List<Txn> _buildTransactions() {
    const merchants = [
      ('Greenleaf Market', Category.groceries, 64.18),
      ('Café Lumen', Category.dining, 8.40),
      ('Metro Transit', Category.transport, 2.75),
      ('Brookside Lettings', Category.home, 1650.00),
      ('Westbrook Outfitters', Category.shopping, 89.00),
      ('Streamly', Category.subscriptions, 12.99),
      ('Payroll · Studio Kaya', Category.income, 4280.00),
      ('Harvest Kitchen', Category.dining, 46.20),
      ('Greenleaf Market', Category.groceries, 38.72),
      ('CityBike', Category.transport, 4.50),
      ('Paperleaf Books', Category.shopping, 27.80),
      ('Cloudbox Storage', Category.subscriptions, 2.99),
      ('Power & Light Co', Category.home, 84.30),
      ('Transfer to Rainy day', Category.transfer, 500.00),
      ('Sunday Bakery', Category.dining, 11.60),
      ('Fuel Stop', Category.transport, 52.10),
      ('Greenleaf Market', Category.groceries, 91.44),
      ('Freelance · Oakline', Category.income, 950.00),
      ('Hearth Homewares', Category.shopping, 64.00),
      ('FitHub', Category.subscriptions, 34.00),
    ];
    final recurring = [
      for (final merchant in merchants)
        if (merchant.$2 != Category.home && merchant.$2 != Category.income) merchant,
    ];
    final random = math.Random(3);
    return [
      for (var i = 0; i < 40; i++)
        () {
          final pool = i < merchants.length ? merchants : recurring;
          final (merchant, category, amount) = pool[i % pool.length];
          final income = category == Category.income;
          return Txn(
            id: 'tx$i',
            merchant: merchant,
            category: category,
            amount: (income ? 1 : -1) * amount * (0.85 + random.nextDouble() * 0.3),
            date: today.subtract(Duration(hours: 3 + i * 17 + random.nextInt(9))),
            accountId: category == Category.shopping || category == Category.dining
                ? 'credit'
                : 'checking',
            pending: i < 2,
          );
        }(),
    ];
  }
}
