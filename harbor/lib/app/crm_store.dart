import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/models/crm_models.dart';

class CrmStore extends ChangeNotifier {
  CrmStore._();

  static final instance = CrmStore._();

  final List<Deal> _deals = List.of(HarborData.deals);
  final List<CrmTask> _tasks = List.of(HarborData.tasks);
  int _ids = 0;

  List<Deal> get deals => List.unmodifiable(_deals);
  List<CrmTask> get tasks => List.unmodifiable(_tasks);

  List<Deal> inStage(Stage stage) => _deals.where((deal) => deal.stage == stage).toList();

  List<Deal> get open => _deals.where((deal) => deal.stage != Stage.won).toList();

  double get pipeline => open.fold(0, (sum, deal) => sum + deal.amount);

  double get won => inStage(Stage.won).fold(0, (sum, deal) => sum + deal.amount);

  int get overdue => _tasks.where((task) => !task.done && task.due.isBefore(_startOfToday)).length;

  DateTime get _startOfToday {
    final today = HarborData.today;
    return DateTime(today.year, today.month, today.day);
  }

  Deal deal(String id) => _deals.firstWhere((deal) => deal.id == id);

  List<Deal> forAccount(Account account) =>
      _deals.where((deal) => deal.account.name == account.name).toList();

  void move(String id, Stage stage) {
    final index = _deals.indexWhere((deal) => deal.id == id);
    if (index < 0 || _deals[index].stage == stage) return;
    final deal = _deals[index];
    _deals[index] = deal.copyWith(
      stage: stage,
      activities: [
        Activity(
          title: 'Moved to ${stage.label}',
          when: HarborData.today,
          color: stage == Stage.won ? ColorRoleToken.success : ColorRoleToken.accent,
        ),
        ...deal.activities,
      ],
    );
    notifyListeners();
  }

  void addNote(String id, String note) {
    final index = _deals.indexWhere((deal) => deal.id == id);
    if (index < 0) return;
    _deals[index] = _deals[index].copyWith(
      activities: [
        Activity(title: note, when: HarborData.today),
        ..._deals[index].activities,
      ],
    );
    notifyListeners();
  }

  void addDeal({
    required String title,
    required Account account,
    required double amount,
    required Stage stage,
    required String owner,
  }) {
    _deals.add(
      Deal(
        id: 'new-${_ids++}',
        title: title,
        account: account,
        owner: owner,
        amount: amount,
        stage: stage,
        closeDate: HarborData.today.add(const Duration(days: 30)),
        health: Health.onTrack,
        activities: [Activity(title: 'Deal created', when: HarborData.today)],
      ),
    );
    notifyListeners();
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) return;
    _tasks[index] = _tasks[index].copyWith(done: !_tasks[index].done);
    notifyListeners();
  }

  void addTask(String title, Account account) {
    _tasks.add(
      CrmTask(id: 'task-${_ids++}', title: title, due: HarborData.today, account: account),
    );
    notifyListeners();
  }

  @visibleForTesting
  void reset() {
    _deals
      ..clear()
      ..addAll(HarborData.deals);
    _tasks
      ..clear()
      ..addAll(HarborData.tasks);
    notifyListeners();
  }
}
