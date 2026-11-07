import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:muse/app/chat_store.dart';
import 'package:muse/main.dart';

void main() {
  setUp(ChatStore.instance.reset);

  for (final (name, size) in [
    ('desktop', const Size(1440, 900)),
    ('phone', const Size(390, 844)),
  ]) {
    testWidgets('a suggestion streams a reply on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MuseApp());
      await tester.pumpAndSettle();

      ChatStore.instance.newChat();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compare three note-taking apps'));
      await tester.pump();
      expect(ChatStore.instance.status, isNot(ChatStatus.ready));

      for (var i = 0; i < 200 && ChatStore.instance.status != ChatStatus.ready; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      expect(find.text('Inkwell'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
