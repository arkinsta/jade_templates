import 'package:jade_ui/jade_ui.dart';

import 'package:muse/ui/chat/chat_view.dart';
import 'package:muse/ui/sidebar/chat_sidebar.dart';

class MuseShell extends StatefulWidget {
  const MuseShell({super.key});

  @override
  State<MuseShell> createState() => _MuseShellState();
}

class _MuseShellState extends State<MuseShell> {
  final _drawer = DrawerLayoutController();
  bool _sidebarOpen = true;

  @override
  void dispose() {
    _drawer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (context.screenWidth < 1024) {
      return DrawerLayout(
        controller: _drawer,
        width: 288,
        backgroundColor: colors.background,
        drawer: ChatSidebar(onNavigate: _drawer.close),
        child: ChatView(onToggleSidebar: _drawer.toggle, sidebarLabel: 'Show chats'),
      );
    }
    return ColoredBox(
      color: colors.background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _sidebarOpen
                ? Row(
                    children: [
                      const ChatSidebar(),
                      Separator(orientation: OrientationToken.vertical, color: colors.separator),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: ChatView(
              onToggleSidebar: () => setState(() => _sidebarOpen = !_sidebarOpen),
              sidebarLabel: _sidebarOpen ? 'Hide sidebar' : 'Show sidebar',
            ),
          ),
        ],
      ),
    );
  }
}
