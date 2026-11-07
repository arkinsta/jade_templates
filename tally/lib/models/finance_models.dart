import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

enum Category {
  groceries('Groceries', HugeIcons.strokeRoundedShoppingBasket01, ColorRoleToken.success),
  dining('Dining', HugeIcons.strokeRoundedRestaurant01, ColorRoleToken.warning),
  transport('Transport', HugeIcons.strokeRoundedCar01, ColorRoleToken.accent),
  home('Home', HugeIcons.strokeRoundedHome01, ColorRoleToken.accent),
  shopping('Shopping', HugeIcons.strokeRoundedShoppingBag02, ColorRoleToken.danger),
  subscriptions('Subscriptions', HugeIcons.strokeRoundedRepeat, ColorRoleToken.warning),
  income('Income', HugeIcons.strokeRoundedMoneyReceive01, ColorRoleToken.success),
  transfer('Transfer', HugeIcons.strokeRoundedArrowDataTransferHorizontal, ColorRoleToken.default_);

  const Category(this.label, this.icon, this.color);

  final String label;
  final List<List<dynamic>> icon;
  final ColorRoleToken color;
}

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.kind,
    required this.number,
    required this.balance,
    required this.change,
    required this.trend,
    required this.icon,
  });

  final String id;
  final String name;
  final String kind;
  final String number;
  final double balance;
  final double change;
  final List<double> trend;
  final List<List<dynamic>> icon;

  Account copyWith({double? balance}) {
    return Account(
      id: id,
      name: name,
      kind: kind,
      number: number,
      balance: balance ?? this.balance,
      change: change,
      trend: trend,
      icon: icon,
    );
  }
}

class Txn {
  const Txn({
    required this.id,
    required this.merchant,
    required this.category,
    required this.amount,
    required this.date,
    required this.accountId,
    this.pending = false,
  });

  final String id;
  final String merchant;
  final Category category;
  final double amount;
  final DateTime date;
  final String accountId;
  final bool pending;
}

class Budget {
  const Budget({required this.category, required this.limit});

  final Category category;
  final double limit;
}

class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.name,
    required this.last4,
    required this.expiry,
    required this.limit,
    required this.spent,
    this.frozen = false,
    this.online = true,
    this.contactless = true,
  });

  final String id;
  final String name;
  final String last4;
  final String expiry;
  final double limit;
  final double spent;
  final bool frozen;
  final bool online;
  final bool contactless;

  PaymentCard copyWith({double? limit, bool? frozen, bool? online, bool? contactless}) {
    return PaymentCard(
      id: id,
      name: name,
      last4: last4,
      expiry: expiry,
      limit: limit ?? this.limit,
      spent: spent,
      frozen: frozen ?? this.frozen,
      online: online ?? this.online,
      contactless: contactless ?? this.contactless,
    );
  }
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
