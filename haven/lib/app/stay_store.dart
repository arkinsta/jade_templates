import 'package:jade_ui/jade_ui.dart';

import 'package:haven/data/haven_data.dart';
import 'package:haven/models/stay_models.dart';

class StayStore extends ChangeNotifier {
  StayStore._();

  static final instance = StayStore._();

  final Set<String> _saved = {'tahoe', 'moorea'};
  final List<Trip> _trips = [
    Trip(
      id: 'trip-0',
      stay: HavenData.stays[4],
      dates: DateTimeRange(
        start: HavenData.today.add(const Duration(days: 21)),
        end: HavenData.today.add(const Duration(days: 26)),
      ),
      guests: 2,
    ),
  ];
  int _ids = 1;

  DateTimeRange dates = DateTimeRange(
    start: HavenData.today.add(const Duration(days: 14)),
    end: HavenData.today.add(const Duration(days: 19)),
  );
  int guests = 2;
  String destination = HavenData.destinations.first;

  bool isSaved(Stay stay) => _saved.contains(stay.id);
  List<Stay> get saved => HavenData.stays.where(isSaved).toList();
  List<Trip> get trips => List.of(_trips)..sort((a, b) => a.dates.start.compareTo(b.dates.start));

  void toggleSaved(Stay stay) {
    _saved.contains(stay.id) ? _saved.remove(stay.id) : _saved.add(stay.id);
    notifyListeners();
  }

  void search({required String destination, required DateTimeRange dates, required int guests}) {
    this.destination = destination;
    this.dates = dates;
    this.guests = guests;
    notifyListeners();
  }

  Trip book(Stay stay, DateTimeRange dates, int guests) {
    final trip = Trip(id: 'trip-${_ids++}', stay: stay, dates: dates, guests: guests);
    _trips.add(trip);
    notifyListeners();
    return trip;
  }

  void cancel(Trip trip) {
    _trips.removeWhere((item) => item.id == trip.id);
    notifyListeners();
  }

  @visibleForTesting
  void reset() {
    _saved
      ..clear()
      ..addAll({'tahoe', 'moorea'});
    _trips.removeWhere((trip) => trip.id != 'trip-0');
    destination = HavenData.destinations.first;
    guests = 2;
    notifyListeners();
  }
}
