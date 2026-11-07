import 'package:intl/intl.dart';
import 'package:jade_ui/jade_ui.dart';

import 'package:loom/models/shop_models.dart';

String _photo(String id, {int width = 900}) =>
    'https://images.unsplash.com/photo-$id?w=$width&q=80&auto=format&fit=crop';

abstract final class LoomData {
  static const heroPhoto = '1556905055-8f358a7a47b2';

  static String photo(String id, {int width = 900}) => _photo(id, width: width);

  static const _apparelSizes = ['XS', 'S', 'M', 'L', 'XL'];
  static const _shoeSizes = ['38', '39', '40', '41', '42', '43', '44'];

  static const products = [
    Product(
      id: 'bomber',
      name: 'Harbour bomber jacket',
      department: Department.apparel,
      price: 185,
      photo: '1591047139829-d91aecb6caea',
      rating: 4.7,
      reviewCount: 128,
      isNew: true,
      swatches: [
        Swatch('Rust', Color(0xFFB4593B)),
        Swatch('Olive', Color(0xFF5B6B4A)),
        Swatch('Ink', Color(0xFF222A3A)),
      ],
      sizes: _apparelSizes,
      description: 'A light bomber in water-resistant recycled nylon with a soft brushed lining. Easy to layer from spring to early winter.',
      details: ['Recycled nylon shell', 'Two-way zip and ribbed cuffs', 'Machine wash cold'],
    ),
    Product(
      id: 'knit',
      name: 'Weekend knit set',
      department: Department.apparel,
      price: 98,
      compareAt: 130,
      photo: '1556905055-8f358a7a47b2',
      rating: 4.5,
      reviewCount: 86,
      swatches: [Swatch('Oat', Color(0xFFE4DCCB)), Swatch('Rust', Color(0xFFB4593B))],
      sizes: _apparelSizes,
      description:
          'A relaxed cotton-blend knit and a ribbed beanie, made for slow Sunday mornings.',
      details: ['70% cotton, 30% wool', 'Relaxed fit', 'Hand wash'],
    ),
    Product(
      id: 'suit',
      name: 'Tailored navy suit',
      department: Department.apparel,
      price: 420,
      photo: '1617137968427-85924c800a22',
      rating: 4.8,
      reviewCount: 54,
      swatches: [Swatch('Navy', Color(0xFF1F2A44)), Swatch('Charcoal', Color(0xFF3A3A3C))],
      sizes: ['46', '48', '50', '52', '54'],
      description:
          'A two-piece suit in stretch wool with a slim, modern cut. Half-lined for warmer days.',
      details: ['Stretch wool blend', 'Half-lined jacket', 'Dry clean only'],
    ),
    Product(
      id: 'runners',
      name: 'Daybreak runners',
      department: Department.shoes,
      price: 139,
      photo: '1560769629-975ec94e6a86',
      rating: 4.6,
      reviewCount: 212,
      isNew: true,
      sizes: _shoeSizes,
      description:
          'Cushioned everyday runners with a breathable mesh upper and a grippy rubber sole.',
      details: ['Engineered mesh upper', 'Recycled foam midsole', 'True to size'],
    ),
    Product(
      id: 'trail',
      name: 'Trail knit sneakers',
      department: Department.shoes,
      price: 159,
      compareAt: 189,
      photo: '1491553895911-0055eca6402d',
      rating: 4.4,
      reviewCount: 97,
      sizes: _shoeSizes,
      description: 'A one-piece knit sneaker that holds up on gravel and still looks good in town.',
      details: ['Knit upper', 'Lugged outsole', 'Runs half a size small'],
    ),
    Product(
      id: 'backpack',
      name: 'Transit backpack 20L',
      department: Department.bags,
      price: 128,
      photo: '1553062407-98eeb64c6a62',
      rating: 4.8,
      reviewCount: 341,
      swatches: [Swatch('Navy', Color(0xFF26324A)), Swatch('Charcoal', Color(0xFF3A3A3C))],
      description: 'A slim daypack with a padded laptop sleeve, a hidden passport pocket and a weatherproof base.',
      details: ['Fits a 16" laptop', 'Water-resistant canvas', 'Lifetime repairs'],
    ),
    Product(
      id: 'tophandle',
      name: 'Rosa top-handle bag',
      department: Department.bags,
      price: 220,
      photo: '1584917865442-de89df76afd3',
      rating: 4.6,
      reviewCount: 44,
      isNew: true,
      swatches: [Swatch('Coral', Color(0xFFD9573F)), Swatch('Black', Color(0xFF1C1C1E))],
      description: 'A structured leather bag with a turn-lock, a detachable strap and room for the essentials.',
      details: ['Full-grain leather', 'Detachable strap', 'Dust bag included'],
    ),
    Product(
      id: 'wicker',
      name: 'Woven basket bag',
      department: Department.bags,
      price: 175,
      photo: '1590874103328-eac38a683ce7',
      rating: 4.3,
      reviewCount: 39,
      description:
          'Hand-woven rattan with a leather flap and handle. The summer bag you’ll keep for years.',
      details: ['Hand-woven rattan', 'Leather trims', 'Cotton lining'],
    ),
    Product(
      id: 'serum',
      name: 'Amber face serum',
      department: Department.beauty,
      price: 38,
      photo: '1608571423902-eed4a5ad8108',
      rating: 4.7,
      reviewCount: 403,
      description: 'A lightweight vitamin C and squalane serum for brighter, calmer skin.',
      details: ['30 ml glass bottle', 'Fragrance free', 'Vegan'],
    ),
    Product(
      id: 'skinset',
      name: 'Botanical skin set',
      department: Department.beauty,
      price: 64,
      compareAt: 82,
      photo: '1611930022073-b7a4ba5fcccd',
      rating: 4.5,
      reviewCount: 158,
      description: 'Cleansing oil, body butter and a balm, made in small batches with plant oils.',
      details: ['Three full-size products', 'Recyclable glass', 'Made in Portugal'],
    ),
    Product(
      id: 'headphones',
      name: 'Studio wireless headphones',
      department: Department.tech,
      price: 249,
      photo: '1505740420928-5e560c06d30e',
      rating: 4.6,
      reviewCount: 275,
      swatches: [Swatch('Black', Color(0xFF1C1C1E)), Swatch('Sand', Color(0xFFD8CBB5))],
      description: 'Over-ear headphones with adaptive noise cancelling and 40 hours of battery.',
      details: ['40h battery', 'USB-C fast charge', 'Folds flat'],
    ),
    Product(
      id: 'watch',
      name: 'Field smartwatch',
      department: Department.tech,
      price: 299,
      photo: '1546868871-7041f2a55e12',
      rating: 4.4,
      reviewCount: 189,
      isNew: true,
      swatches: [Swatch('Graphite', Color(0xFF48484A)), Swatch('Chalk', Color(0xFFEDEDE9))],
      description: 'Tracks sleep, workouts and heart rate, and lasts a full week between charges.',
      details: ['7-day battery', 'Water resistant to 50 m', 'Works with iOS and Android'],
    ),
  ];

  static const reviews = [
    Review(
      author: 'Ines M.',
      rating: 5,
      date: 'Oct 28',
      body: 'Even better in person. The quality is obvious the moment you pick it up.',
    ),
    Review(
      author: 'Daniel K.',
      rating: 4,
      date: 'Oct 14',
      body: 'Fits as described and arrived in two days. Wish there were more colours.',
    ),
    Review(
      author: 'Akosua B.',
      rating: 5,
      date: 'Sep 30',
      body: 'My second one. I gave the first to my sister and immediately regretted it.',
    ),
  ];

  static const freeShippingThreshold = 150.0;

  static String money(double value) => NumberFormat.simpleCurrency(name: 'USD').format(value);

  static String price(double value) =>
      NumberFormat.simpleCurrency(name: 'USD', decimalDigits: value % 1 == 0 ? 0 : 2).format(value);
}
