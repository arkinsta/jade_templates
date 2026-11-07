import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:relay/app/mail_store.dart';
import 'package:relay/main.dart';

void main() {
  setUp(MailStore.instance.reset);

  for (final (name, size, subject) in [
    ('desktop', const Size(1440, 900), 'Contract draft for the Lumen rebrand'),
    ('tablet', const Size(900, 1000), 'Dinner on Saturday?'),
    ('phone', const Size(390, 844), 'Print proofs ready for approval'),
  ]) {
    testWidgets('opening and archiving a message works on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const RelayApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text(subject).first);
      await tester.pumpAndSettle();
      expect(find.byType(SelectableText), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Archive').first);
      await tester.pumpAndSettle();
      expect(find.text(subject), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  }
}
