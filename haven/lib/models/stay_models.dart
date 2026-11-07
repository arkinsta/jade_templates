import 'package:hugeicons/hugeicons.dart';
import 'package:jade_ui/jade_ui.dart';

enum StayCategory {
  beachfront('Beachfront', HugeIcons.strokeRoundedBeach),
  cabins('Cabins', HugeIcons.strokeRoundedTree06),
  pools('Pools', HugeIcons.strokeRoundedSwimming),
  countryside('Countryside', HugeIcons.strokeRoundedMountain),
  tropical('Tropical', HugeIcons.strokeRoundedSun03),
  design('Design', HugeIcons.strokeRoundedBuilding06);

  const StayCategory(this.label, this.icon);

  final String label;
  final List<List<dynamic>> icon;
}

class Amenity {
  const Amenity(this.label, this.icon);

  final String label;
  final List<List<dynamic>> icon;
}

class Stay {
  const Stay({
    required this.id,
    required this.title,
    required this.location,
    required this.category,
    required this.photos,
    required this.nightly,
    required this.rating,
    required this.reviews,
    required this.guests,
    required this.bedrooms,
    required this.baths,
    required this.host,
    required this.description,
    required this.amenities,
    this.superhost = false,
  });

  final String id;
  final String title;
  final String location;
  final StayCategory category;
  final List<String> photos;
  final double nightly;
  final double rating;
  final int reviews;
  final int guests;
  final int bedrooms;
  final int baths;
  final String host;
  final String description;
  final List<Amenity> amenities;
  final bool superhost;
}

class Trip {
  const Trip({required this.id, required this.stay, required this.dates, required this.guests});

  final String id;
  final Stay stay;
  final DateTimeRange dates;
  final int guests;

  int get nights => dates.end.difference(dates.start).inDays;
}
