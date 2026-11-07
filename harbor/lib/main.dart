import 'package:jade_ui/jade_ui.dart';

import 'package:harbor/app/settings.dart';
import 'package:harbor/ui/shell/harbor_shell.dart';

void main() {
  runApp(const HarborApp());
}

class HarborApp extends StatelessWidget {
  const HarborApp({super.key});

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
        title: 'Harbor',
        debugShowCheckedModeBanner: false,
        fontFamily: 'Geist',
        theme: _theme(ThemeData.light()),
        darkTheme: _theme(ThemeData.dark()),
        themeMode: settings.themeMode,
        accent: settings.accent,
        home: const HarborShell(),
      ),
    );
  }
}
