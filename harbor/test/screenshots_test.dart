import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:harbor/app/settings.dart';
import 'package:harbor/main.dart';

const _enabled = bool.fromEnvironment('SCREENSHOTS');

void main() {
  setUpAll(() async {
    final geist = FontLoader('Geist')
      ..addFont(rootBundle.load('assets/fonts/geist/Geist-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/geist/Geist-Medium.ttf'));
    await geist.load();
  });

  for (final (device, size) in [('desktop', Size(1440, 900)), ('mobile', Size(390, 844))]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('$device ${mode.name}', skip: !_enabled, (tester) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        Settings.instance.themeMode = mode;
        await tester.pumpWidget(const HarborApp());
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pump(const Duration(seconds: 1));
        await expectLater(
          find.byType(HarborApp),
          matchesGoldenFile('../../screenshots/harbor/$device-${mode.name}.png'),
        );
      });
    }
  }
}
