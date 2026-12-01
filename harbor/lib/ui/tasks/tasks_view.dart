import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/app/crm_store.dart';
import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/models/crm_models.dart';
import 'package:harbor/ui/widgets/page.dart';

class TasksView extends StatefulWidget {
  const TasksView({super.key});

  @override
  State<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<TasksView> {
  final _input = TextEditingController();
  int _filter = 0;
  Account _account = HarborData.accounts.first;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final title = _input.text.trim();
    if (title.isEmpty) return;
    CrmStore.instance.addTask(title, _account);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final today = DateTime(HarborData.today.year, HarborData.today.month, HarborData.today.day);
    return ListenableBuilder(
      listenable: CrmStore.instance,
      builder: (context, _) {
        final store = CrmStore.instance;
        final tasks = store.tasks
            .where(
              (task) => switch (_filter) {
                1 => !task.done,
                2 => task.done,
                _ => true,
              },
            )
            .toList();
        final groups = <(String, List<CrmTask>)>[
          ('Overdue', tasks.where((t) => !t.done && t.due.isBefore(today)).toList()),
          (
            'Today',
            tasks
                .where(
                  (t) =>
                      !t.due.isBefore(today) && t.due.isBefore(today.add(const Duration(days: 1))),
                )
                .toList(),
          ),
          (
            'Upcoming',
            tasks.where((t) => !t.due.isBefore(today.add(const Duration(days: 1)))).toList(),
          ),
          ('Done earlier', tasks.where((t) => t.done && t.due.isBefore(today)).toList()),
        ].where((group) => group.$2.isNotEmpty).toList();
        final remaining = store.tasks.where((task) => !task.done).length;

        return CrmPage(
          title: 'Tasks',
          subtitle: '$remaining open · ${store.overdue} overdue',
          actions: [
            Tabs(
              variant: TabsVariant.secondary,
              size: SizeToken.sm,
              selectedIndex: _filter,
              onChanged: (index) => setState(() => _filter = index),
              tabs: const [
                Tab(label: Text('All')),
                Tab(label: Text('Open')),
                Tab(label: Text('Done')),
              ],
            ),
          ],
          children: [
            Surface(
              color: colors.surface,
              radius: RadiusToken.r2xl,
              padding: const EdgeInsets.all(10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Input(
                      controller: _input,
                      size: SizeToken.sm,
                      variant: FieldVariant.secondary,
                      placeholder: 'Add a task and press Enter',
                      leading: const PlusIcon(),
                      onSubmitted: (_) => _add(),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: Select<Account>(
                      size: SizeToken.sm,
                      variant: FieldVariant.secondary,
                      value: _account,
                      items: [
                        for (final account in HarborData.accounts)
                          SelectItem(value: account, label: account.name),
                      ],
                      onChanged: (value) => setState(() => _account = value ?? _account),
                    ),
                  ),
                  Button.primary(
                    size: ButtonSize.sm,
                    onPressed: _add,
                    child: const Text('Add task'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (groups.isEmpty)
              EmptyState(
                leading: HugeIcon(
                  icon: HugeIcons.strokeRoundedTaskDone01,
                  size: 28,
                  color: colors.muted,
                ),
                title: const Text('Nothing here'),
                description: const Text('Tasks you add or finish show up in this list.'),
              ),
            for (final (title, items) in groups) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                child: Row(
                  spacing: 8,
                  children: [
                    JadeText(
                      title,
                      style: context.text.sm.copyWith(
                        color: title == 'Overdue' ? colors.danger.softForeground : colors.muted,
                      ),
                    ),
                    JadeText(
                      '${items.length}',
                      style: context.text.xs.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ),
              Surface(
                color: colors.surface,
                radius: RadiusToken.r2xl,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Column(
                  children: [
                    for (final (i, task) in items.indexed) ...[
                      if (i > 0) const Separator(indent: 36),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          spacing: 12,
                          children: [
                            Checkbox(
                              isSelected: task.done,
                              onChanged: (_) => store.toggleTask(task.id),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  JadeText(
                                    task.title,
                                    style: context.text.sm.copyWith(
                                      color: task.done ? colors.muted : null,
                                      decoration: task.done ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  JadeText(
                                    task.account.name,
                                    style: context.text.xs.copyWith(color: colors.muted),
                                  ),
                                ],
                              ),
                            ),
                            JadeText(
                              HarborData.relative(task.due),
                              style: context.text.xs.copyWith(
                                color: !task.done && task.due.isBefore(today)
                                    ? colors.danger.softForeground
                                    : colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
