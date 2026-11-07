import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:harbor/main.dart';

void main() {
  for (final (name, size) in [
    ('desktop', const Size(1440, 900)),
    ('phone', const Size(390, 844)),
  ]) {
    testWidgets('every $name screen builds', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const HarborApp());
      await tester.pumpAndSettle();
      final nav = find.byType(Sidebar).evaluate().isNotEmpty
          ? find.byType(Sidebar)
          : find.byType(BottomTabBar);
      for (final label in ['Pipeline', 'Accounts', 'Contacts', 'Tasks', 'Home']) {
        await tester.tap(find.descendant(of: nav, matching: find.text(label)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
