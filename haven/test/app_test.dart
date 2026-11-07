import 'package:flutter_test/flutter_test.dart';
import 'package:jade_ui/jade_ui.dart';
import 'package:haven/app/stay_store.dart';
import 'package:haven/data/haven_data.dart';
import 'package:haven/main.dart';
import 'package:haven/ui/widgets/stay_widgets.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(StayStore.instance.reset);

  test('booking adds a trip and cancelling removes it', () {
    final store = StayStore.instance;
    final before = store.trips.length;
    final trip = store.book(HavenData.stays.first, store.dates, 2);
    expect(store.trips.length, before + 1);
    expect(trip.nights, 5);
    store.cancel(trip);
    expect(store.trips.length, before);
  });

  for (final (name, size) in [
    ('desktop', const Size(1440, 900)),
    ('phone', const Size(390, 844)),
  ]) {
    testWidgets('explore builds on $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const HavenApp());
      await _settle(tester);
      expect(find.byType(StayCard), findsWidgets);
      expect(find.text('All stays'), findsOneWidget);
    });
  }
}
