import 'package:jade_ui/jade_ui.dart';

import 'package:tally/data/tally_data.dart';
import 'package:tally/models/finance_models.dart';

class FinanceStore extends ChangeNotifier {
  FinanceStore._();

  static final instance = FinanceStore._();

  final List<Account> _accounts = List.of(TallyData.accounts);
  final List<Txn> _transactions = List.of(TallyData.transactions);
  final List<PaymentCard> _cards = List.of(TallyData.cards);
  int _ids = 0;

  List<Account> get accounts => List.unmodifiable(_accounts);
  List<Txn> get transactions => List.of(_transactions)..sort((a, b) => b.date.compareTo(a.date));
  List<PaymentCard> get cards => List.unmodifiable(_cards);

  double get netWorth => _accounts.fold(0, (sum, account) => sum + account.balance);

  double get cash => _accounts
      .where((account) => account.kind == 'Checking' || account.kind == 'Savings')
      .fold(0, (sum, account) => sum + account.balance);

  Account account(String id) => _accounts.firstWhere((account) => account.id == id);

  List<Txn> get thisMonth => _transactions
      .where(
        (txn) => txn.date.month == TallyData.today.month && txn.date.year == TallyData.today.year,
      )
      .toList();

  double get spentThisMonth => thisMonth
      .where((txn) => txn.amount < 0 && txn.category != Category.transfer)
      .fold(0, (sum, txn) => sum - txn.amount);

  double get earnedThisMonth =>
      thisMonth.where((txn) => txn.amount > 0).fold(0, (sum, txn) => sum + txn.amount);

  double spentIn(Category category) => _transactions
      .where((txn) => txn.category == category && txn.amount < 0)
      .where((txn) => TallyData.today.difference(txn.date).inDays < 30)
      .fold(0, (sum, txn) => sum - txn.amount);

  void send({required String to, required double amount, required String fromId}) {
    _adjust(fromId, -amount);
    _transactions.add(
      Txn(
        id: 'new-${_ids++}',
        merchant: to,
        category: Category.transfer,
        amount: -amount,
        date: TallyData.today,
        accountId: fromId,
        pending: true,
      ),
    );
    notifyListeners();
  }

  void transfer({required String fromId, required String toId, required double amount}) {
    _adjust(fromId, -amount);
    _adjust(toId, amount);
    _transactions.add(
      Txn(
        id: 'new-${_ids++}',
        merchant: 'Transfer to ${account(toId).name}',
        category: Category.transfer,
        amount: -amount,
        date: TallyData.today,
        accountId: fromId,
      ),
    );
    notifyListeners();
  }

  void updateCard(PaymentCard card) {
    final index = _cards.indexWhere((item) => item.id == card.id);
    if (index < 0) return;
    _cards[index] = card;
    notifyListeners();
  }

  void _adjust(String id, double delta) {
    final index = _accounts.indexWhere((account) => account.id == id);
    if (index < 0) return;
    _accounts[index] = _accounts[index].copyWith(balance: _accounts[index].balance + delta);
  }

  @visibleForTesting
  void reset() {
    _accounts
      ..clear()
      ..addAll(TallyData.accounts);
    _transactions
      ..clear()
      ..addAll(TallyData.transactions);
    _cards
      ..clear()
      ..addAll(TallyData.cards);
    notifyListeners();
  }
}
