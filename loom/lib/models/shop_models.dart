import 'package:jade_ui/jade_ui.dart';

enum Department {
  apparel('Apparel'),
  shoes('Shoes'),
  bags('Bags'),
  beauty('Beauty'),
  tech('Tech');

  const Department(this.label);

  final String label;
}

class Swatch {
  const Swatch(this.name, this.color);

  final String name;
  final Color color;
}

class Review {
  const Review({
    required this.author,
    required this.rating,
    required this.body,
    required this.date,
  });

  final String author;
  final double rating;
  final String body;
  final String date;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.department,
    required this.price,
    required this.photo,
    required this.rating,
    required this.reviewCount,
    required this.description,
    this.compareAt,
    this.swatches = const [],
    this.sizes = const [],
    this.isNew = false,
    this.details = const [],
  });

  final String id;
  final String name;
  final Department department;
  final double price;
  final double? compareAt;
  final String photo;
  final double rating;
  final int reviewCount;
  final String description;
  final List<Swatch> swatches;
  final List<String> sizes;
  final bool isNew;
  final List<String> details;

  bool get onSale => compareAt != null;
}

class CartLine {
  const CartLine({required this.product, required this.quantity, this.swatch, this.size});

  final Product product;
  final int quantity;
  final Swatch? swatch;
  final String? size;

  String get key => '${product.id}-${swatch?.name}-$size';

  double get total => product.price * quantity;

  String get variant => [?swatch?.name, ?size].join(' · ');

  CartLine copyWith({int? quantity}) {
    return CartLine(
      product: product,
      quantity: quantity ?? this.quantity,
      swatch: swatch,
      size: size,
    );
  }
}
