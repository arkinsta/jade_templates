import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:haven/app/settings.dart';
import 'package:haven/data/haven_data.dart';
import 'package:haven/main.dart';
import 'package:haven/ui/widgets/stay_widgets.dart';

const _enabled = bool.fromEnvironment('SCREENSHOTS');

void main() {
  setUpAll(() async {
    HttpOverrides.global = null;
    Photo.useCache = false;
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
        await tester.pumpWidget(const SizedBox());
        final context = tester.element(find.byType(SizedBox));
        await tester.runAsync(
          () => Future.wait([
            for (final stay in HavenData.stays)
              for (final id in stay.photos)
                precacheImage(NetworkImage(HavenData.photo(id, width: 700)), context),
          ]),
        );
        await tester.pumpWidget(const HavenApp());
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pump(const Duration(seconds: 1));
        await expectLater(
          find.byType(HavenApp),
          matchesGoldenFile('../../screenshots/haven/$device-${mode.name}.png'),
        );
      });
    }
  }
}
