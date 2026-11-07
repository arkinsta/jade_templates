import 'package:jade_ui/jade_ui.dart';

class Settings extends ChangeNotifier {
  Settings._();

  static final instance = Settings._();

  static const accents = [
    Color(0xFF7C3AED),
    Color(0xFF4F46E5),
    Color(0xFF0485F7),
    Color(0xFF0E9F6E),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
  ];

  ThemeMode _themeMode = ThemeMode.system;
  Color _accent = accents.first;

  ThemeMode get themeMode => _themeMode;
  Color get accent => _accent;

  set themeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    notifyListeners();
  }

  set accent(Color value) {
    if (value == _accent) return;
    _accent = value;
    notifyListeners();
  }

  void toggleBrightness(Brightness current) {
    themeMode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
  }
}
