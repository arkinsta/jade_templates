import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:loom/app/settings.dart';
import 'package:loom/main.dart';

import 'dart:io';

import 'package:loom/data/loom_data.dart';
import 'package:loom/ui/widgets/shop_widgets.dart';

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
            precacheImage(NetworkImage(LoomData.photo(LoomData.heroPhoto, width: 1600)), context),
            for (final id in [
              '1584917865442-de89df76afd3',
              '1560769629-975ec94e6a86',
              '1608571423902-eed4a5ad8108',
            ])
              precacheImage(NetworkImage(LoomData.photo(id, width: 700)), context),
            for (final product in LoomData.products)
              precacheImage(NetworkImage(LoomData.photo(product.photo, width: 600)), context),
          ]),
        );
        await tester.pumpWidget(const LoomApp());
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pump(const Duration(seconds: 1));
        await expectLater(
          find.byType(LoomApp),
          matchesGoldenFile('../../screenshots/loom/$device-${mode.name}.png'),
        );
      });
    }
  }
}
