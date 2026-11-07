import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/app/crm_store.dart';
import 'package:harbor/data/harbor_data.dart';
import 'package:harbor/ui/accounts/accounts_view.dart';
import 'package:harbor/ui/contacts/contacts_view.dart';
import 'package:harbor/ui/home/home_view.dart';
import 'package:harbor/ui/pipeline/pipeline_view.dart';
import 'package:harbor/ui/tasks/tasks_view.dart';
import 'package:harbor/ui/widgets/page.dart';

class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.selectTab, required super.child});

  final ValueChanged<int> selectTab;

  static ShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShellScope>();
  }

  @override
  bool updateShouldNotify(ShellScope oldWidget) => oldWidget.selectTab != selectTab;
}

class _Destination {
  const _Destination(this.label, this.icon, this.builder, {this.section});

  final String label;
  final List<List<dynamic>> icon;
  final WidgetBuilder builder;
  final String? section;
}

class HarborShell extends StatefulWidget {
  const HarborShell({super.key});

  @override
  State<HarborShell> createState() => _HarborShellState();
}

class _HarborShellState extends State<HarborShell> {
  final _controller = TabScaffoldController();

  static final _destinations = [
    _Destination('Home', HugeIcons.strokeRoundedHome01, (_) => const HomeView()),
    _Destination(
      'Pipeline',
      HugeIcons.strokeRoundedKanban,
      (_) => const PipelineView(),
      section: 'Records',
    ),
    _Destination('Accounts', HugeIcons.strokeRoundedBuilding03, (_) => const AccountsView()),
    _Destination('Contacts', HugeIcons.strokeRoundedContact01, (_) => const ContactsView()),
    _Destination(
      'Tasks',
      HugeIcons.strokeRoundedTaskDone01,
      (_) => const TasksView(),
      section: 'Work',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _controller.index = index);

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      selectTab: _select,
      child: TabScaffold(
        controller: _controller,
        tabCount: _destinations.length,
        widthBreakpoint: 1024,
        sidebar: _sidebar(context),
        tabBar: BottomTabBar(
          currentIndex: _controller.index,
          onChanged: _select,
          items: [
            for (final destination in _destinations)
              BottomTabBarItem(
                icon: HugeIcon(icon: destination.icon),
                label: destination.label,
              ),
          ],
        ),
        builder: (context, index) => _destinations[index].builder(context),
      ),
    );
  }

  Widget _sidebar(BuildContext context) {
    final colors = context.colors;
    return Sidebar(
      width: 232,
      backgroundColor: colors.background,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
        child: Row(
          spacing: 10,
          children: [
            Surface(
              color: colors.accent.base,
              radius: RadiusToken.lg,
              width: 26,
              height: 26,
              alignment: Alignment.center,
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedAnchor,
                size: 15,
                color: colors.accent.foreground,
              ),
            ),
            Expanded(child: JadeText(HarborData.team, style: context.text.sm)),
            const ThemeToggle(),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: CrmStore.instance,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            for (final (i, destination) in _destinations.indexed) ...[
              if (destination.section case final section?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 6),
                  child: JadeText(section, style: context.text.xs.copyWith(color: colors.muted)),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: ListTile(
                  isSelected: i == _controller.index,
                  radius: RadiusToken.xl,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  leading: HugeIcon(
                    icon: destination.icon,
                    size: 17,
                    color: i == _controller.index ? colors.foreground : colors.muted,
                  ),
                  title: Text(destination.label, style: context.text.sm),
                  trailing: destination.label == 'Tasks' && CrmStore.instance.overdue > 0
                      ? Chip(
                          size: SizeToken.sm,
                          color: ColorRoleToken.danger,
                          label: Text('${CrmStore.instance.overdue}'),
                        )
                      : null,
                  onTap: () => _select(i),
                ),
              ),
            ],
          ],
        ),
      ),
      footer: const Padding(
        padding: EdgeInsets.all(12),
        child: User(
          avatarName: HarborData.userName,
          size: SizeToken.sm,
          name: Text(HarborData.userName),
          description: Text(HarborData.userEmail),
        ),
      ),
    );
  }
}
