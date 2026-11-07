import 'package:jade_ui/jade_ui.dart';

import 'package:relay/app/settings.dart';
import 'package:relay/ui/shell/relay_shell.dart';

void main() {
  runApp(const RelayApp());
}

class RelayApp extends StatelessWidget {
  const RelayApp({super.key});

  ThemeData _theme(ThemeData base) {
    final type = base.typography;
    TextStyle heading(TextStyle style) => style.copyWith(fontWeight: FontWeight.w500);
    return base.copyWith(
      typography: type.copyWith(
        h1: heading(type.h1),
        h2: heading(type.h2),
        h3: heading(type.h3),
        h4: heading(type.h4),
        h5: heading(type.h5),
        h6: heading(type.h6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Settings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => JadeApp(
        title: 'Relay',
        debugShowCheckedModeBanner: false,
        fontFamily: 'Geist',
        theme: _theme(ThemeData.light()),
        darkTheme: _theme(ThemeData.dark()),
        themeMode: settings.themeMode,
        accent: settings.accent,
        home: const RelayShell(),
      ),
    );
  }
}
