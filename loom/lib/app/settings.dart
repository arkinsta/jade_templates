import 'package:jade_ui/jade_ui.dart';

class Settings extends ChangeNotifier {
  Settings._();

  static final instance = Settings._();

  static const accents = [
    Color(0xFFBD532D),
    Color(0xFF4F46E5),
    Color(0xFF0373D8),
    Color(0xFF09835A),
    Color(0xFFD72675),
    Color(0xFFC84A08),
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
