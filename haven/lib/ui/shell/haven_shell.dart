import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:haven/app/settings.dart';
import 'package:haven/data/haven_data.dart';
import 'package:haven/ui/explore/explore_view.dart';
import 'package:haven/ui/trips/trips_view.dart';
import 'package:haven/ui/widgets/stay_widgets.dart';

class HavenShell extends StatefulWidget {
  const HavenShell({super.key});

  @override
  State<HavenShell> createState() => _HavenShellState();
}

class _HavenShellState extends State<HavenShell> {
  final _controller = TabScaffoldController();
  int _desktopPage = 0;

  static const _pages = [
    ('Explore', HugeIcons.strokeRoundedSearch01),
    ('Wishlists', HugeIcons.strokeRoundedFavourite),
    ('Trips', HugeIcons.strokeRoundedLuggage01),
    ('Profile', HugeIcons.strokeRoundedUserCircle),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _page(int index, {required bool mobile}) {
    final padding = mobile
        ? const EdgeInsets.fromLTRB(16, 4, 16, 120)
        : const EdgeInsets.fromLTRB(40, 24, 40, 64);
    final title = _pages[index].$1;
    final body = switch (index) {
      0 => const ExploreView(),
      1 => const WishlistContents(),
      2 => const TripsContents(),
      _ => const _Profile(),
    };
    return Scaffold(
      appBar: mobile
          ? AppBar(
              centerTitle: false,
              title: index == 0 ? const _Brand() : Text(title),
              actions: const [ThemeToggle()],
            )
          : null,
      maxBodyWidth: index == 0 ? 1440 : 1100,
      scrollBody: ScrollBody(
        padding: padding,
        children: [
          if (!mobile && index != 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: JadeText(title, style: context.text.h4),
            ),
          body,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (context.screenWidth >= 900) {
      return Scaffold(
        body: Column(
          children: [
            Navbar(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              brand: GestureDetector(
                onTap: () => setState(() => _desktopPage = 0),
                child: const MouseRegion(cursor: SystemMouseCursors.click, child: _Brand()),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  for (final (i, (label, _)) in _pages.indexed.skip(1).take(2))
                    Button.ghost(
                      size: ButtonSize.sm,
                      onPressed: () => setState(() => _desktopPage = i),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: _desktopPage == i ? colors.foreground : colors.muted,
                        ),
                      ),
                    ),
                  const ThemeToggle(),
                  Dropdown(
                    placement: PlacementToken.bottomRight,
                    trigger: const Avatar(name: HavenData.userName, size: SizeToken.sm),
                    items: [
                      DropdownItem(
                        label: const Text('Profile'),
                        onTap: () => setState(() => _desktopPage = 3),
                      ),
                      DropdownItem(
                        label: const Text('Trips'),
                        onTap: () => setState(() => _desktopPage = 2),
                      ),
                      const DropdownSeparator(),
                      DropdownItem(
                        label: const Text('Log out'),
                        onTap: () => ToastManager.show(
                          context,
                          title: const Text('This is a demo, so you’re staying'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: _page(_desktopPage, mobile: false)),
          ],
        ),
      );
    }
    return TabScaffold(
      controller: _controller,
      tabCount: _pages.length,
      tabBar: BottomTabBar(
        currentIndex: _controller.index,
        onChanged: (index) => setState(() => _controller.index = index),
        items: [
          for (final (label, icon) in _pages)
            BottomTabBarItem(
              icon: HugeIcon(icon: icon),
              label: label,
            ),
        ],
      ),
      builder: (context, index) => _page(index, mobile: true),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        HugeIcon(
          icon: HugeIcons.strokeRoundedHome09,
          size: 24,
          color: colors.accent.softForeground,
        ),
        JadeText(
          'haven',
          style: context.text.lg.copyWith(color: colors.accent.softForeground),
          weight: FontWeight.w500,
        ),
      ],
    );
  }
}

class _Profile extends StatefulWidget {
  const _Profile();

  @override
  State<_Profile> createState() => _ProfileState();
}

class _ProfileState extends State<_Profile> {
  bool _deals = true;
  bool _reminders = true;

  @override
  Widget build(BuildContext context) {
    final settings = Settings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Card(
            padding: const EdgeInsets.all(18),
            child: Row(
              spacing: 14,
              children: [
                const Avatar(name: HavenData.userName, size: SizeToken.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JadeText(HavenData.userName, style: context.text.lg),
                      JadeText(
                        '${HavenData.userEmail} · Member since 2022',
                        style: context.text.sm.copyWith(color: context.colors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Card(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 18,
              children: [
                JadeText('Appearance', style: context.text.sm, weight: FontWeight.w500),
                ToggleButtonGroup(
                  fullWidth: true,
                  selectedValue: settings.themeMode,
                  onChanged: (value) {
                    if (value is ThemeMode) settings.themeMode = value;
                  },
                  children: const [
                    ToggleButton(value: ThemeMode.light, child: Text('Light')),
                    ToggleButton(value: ThemeMode.dark, child: Text('Dark')),
                    ToggleButton(value: ThemeMode.system, child: Text('System')),
                  ],
                ),
                ColorSwatchPicker(
                  colors: Settings.accents,
                  value: settings.accent,
                  onChanged: (color) => settings.accent = color,
                ),
              ],
            ),
          ),
          Card(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 18,
              children: [
                JadeText('Notifications', style: context.text.sm, weight: FontWeight.w500),
                Switch(
                  label: const Text('Travel deals'),
                  description: const Text('Price drops on stays in your wishlist.'),
                  isSelected: _deals,
                  onChanged: (value) => setState(() => _deals = value),
                ),
                Switch(
                  label: const Text('Trip reminders'),
                  description: const Text('Check-in details a day before you arrive.'),
                  isSelected: _reminders,
                  onChanged: (value) => setState(() => _reminders = value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
