import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:haven/models/stay_models.dart';

abstract final class HavenData {
  static const userName = 'Yaw Boateng';
  static const userEmail = 'yaw@haven.travel';

  static final DateTime today = DateTime(2026, 11, 6);

  static String photo(String id, {int width = 900}) =>
      'https://images.unsplash.com/photo-$id?w=$width&q=75&auto=format&fit=crop';

  static const wifi = Amenity('Fast wifi', HugeIcons.strokeRoundedWifi01);
  static const pool = Amenity('Private pool', HugeIcons.strokeRoundedSwimming);
  static const kitchen = Amenity('Full kitchen', HugeIcons.strokeRoundedDish01);
  static const parking = Amenity('Free parking', HugeIcons.strokeRoundedCar01);
  static const fireplace = Amenity('Fireplace', HugeIcons.strokeRoundedFire);
  static const air = Amenity('Air conditioning', HugeIcons.strokeRoundedSnow);
  static const washer = Amenity('Washer', HugeIcons.strokeRoundedWashingMachine);
  static const tv = Amenity('TV', HugeIcons.strokeRoundedTv01);
  static const coffee = Amenity('Coffee maker', HugeIcons.strokeRoundedCoffee01);
  static const gym = Amenity('Gym', HugeIcons.strokeRoundedWorkoutRun);

  static const destinations = [
    'Anywhere',
    'Indonesia',
    'California',
    'French Polynesia',
    'New York',
    'Ghana',
    'Spain',
  ];

  static const stays = [
    Stay(
      id: 'uluwatu',
      title: 'Cliff house with an ocean pool',
      location: 'Uluwatu, Indonesia',
      category: StayCategory.pools,
      photos: [
        '1571896349842-33c89424de2d',
        '1566073771259-6a8506099945',
        '1505691938895-1758d7feb511',
      ],
      nightly: 340,
      rating: 4.96,
      reviews: 214,
      guests: 6,
      bedrooms: 3,
      baths: 3,
      host: 'Made',
      superhost: true,
      description:
          'Perched above the Indian Ocean, with an infinity pool that seems to run straight into the sea. '
          'Mornings start with coffee on the deck and evenings end with sunsets you’ll talk about for years.',
      amenities: [pool, wifi, air, kitchen, parking, coffee],
    ),
    Stay(
      id: 'tahoe',
      title: 'A-frame cabin in the pines',
      location: 'Lake Tahoe, California',
      category: StayCategory.cabins,
      photos: [
        '1510798831971-661eb04b3739',
        '1449844908441-8829872d2607',
        '1502672260266-1c1ef2d93688',
      ],
      nightly: 215,
      rating: 4.91,
      reviews: 388,
      guests: 4,
      bedrooms: 2,
      baths: 1,
      host: 'Claire',
      superhost: true,
      description:
          'A warm timber A-frame ten minutes from the lake. Light the wood stove, pull a blanket over and '
          'watch the snow come down through the tall front windows.',
      amenities: [fireplace, wifi, kitchen, parking, washer, coffee],
    ),
    Stay(
      id: 'moorea',
      title: 'Lagoon villa with a plunge pool',
      location: 'Moorea, French Polynesia',
      category: StayCategory.tropical,
      photos: [
        '1520250497591-112f2f40a3f4',
        '1522708323590-d24dbb6b0267',
        '1493809842364-78817add7ffb',
      ],
      nightly: 520,
      rating: 4.98,
      reviews: 96,
      guests: 2,
      bedrooms: 1,
      baths: 1,
      host: 'Teva',
      description:
          'Step from your bedroom into clear turquoise water. Snorkel gear, kayaks and a daily breakfast '
          'basket are included.',
      amenities: [pool, air, wifi, coffee, tv],
    ),
    Stay(
      id: 'hudson',
      title: 'Family home with a big garden',
      location: 'Hudson Valley, New York',
      category: StayCategory.countryside,
      photos: [
        '1475855581690-80accde3ae2b',
        '1502672260266-1c1ef2d93688',
        '1505691938895-1758d7feb511',
      ],
      nightly: 290,
      rating: 4.88,
      reviews: 142,
      guests: 8,
      bedrooms: 4,
      baths: 2,
      host: 'Ruth',
      description:
          'An old farmhouse with a new kitchen, an acre of lawn and an orchard. Two hours from the city and '
          'a world away from it.',
      amenities: [kitchen, wifi, washer, parking, fireplace, tv],
    ),
    Stay(
      id: 'busua',
      title: 'Beach bungalow steps from the surf',
      location: 'Busua, Ghana',
      category: StayCategory.beachfront,
      photos: [
        '1499793983690-e29da59ef1c2',
        '1518780664697-55e3ad937233',
        '1493809842364-78817add7ffb',
      ],
      nightly: 120,
      rating: 4.93,
      reviews: 167,
      guests: 3,
      bedrooms: 1,
      baths: 1,
      host: 'Kofi',
      superhost: true,
      description:
          'Fall asleep to the sound of waves in a breezy bungalow right on the sand. Surf lessons and fresh '
          'grilled fish are a short walk away.',
      amenities: [wifi, coffee, parking, air],
    ),
    Stay(
      id: 'marbella',
      title: 'Modern villa with a pool',
      location: 'Marbella, Spain',
      category: StayCategory.design,
      photos: [
        '1564013799919-ab600027ffc6',
        '1512917774080-9991f1c4c750',
        '1501785888041-af3ef285b470',
      ],
      nightly: 610,
      rating: 4.9,
      reviews: 73,
      guests: 10,
      bedrooms: 5,
      baths: 5,
      host: 'Lucía',
      description:
          'Clean lines, wide terraces and a long pool facing the mountains. Ideal for a big group that '
          'likes to cook together and swim before breakfast.',
      amenities: [pool, gym, air, kitchen, wifi, parking, tv, washer],
    ),
  ];

  static const reviews = [
    ('Hannah', 'October 2026', 'Even better than the photos. The host thought of everything.'),
    (
      'Marcus',
      'September 2026',
      'Quiet, spotless and the view at sunset is unreal. We’ll be back.',
    ),
    ('Aiko', 'August 2026', 'Great location and really easy check-in. The bed was so comfortable.'),
  ];

  static String money(double value) =>
      NumberFormat.simpleCurrency(name: 'USD', decimalDigits: 0).format(value);

  static String range(DateTimeRange range) {
    final start = DateFormat.MMMd().format(range.start);
    final end = range.start.month == range.end.month
        ? DateFormat.d().format(range.end)
        : DateFormat.MMMd().format(range.end);
    return '$start – $end';
  }
}
