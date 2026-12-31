// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

class Product {
  const Product({required this.name, required this.price, required this.image});

  factory Product.fromJson(Map<String, dynamic> json) {
    final product = Product(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String? ?? '',
    );
    if (product.name.isEmpty || product.price < 0) {
      throw const FormatException('A product needs a name and a price');
    }
    return product;
  }

  /// Unique in the menu. The order server identifies products by name.
  final String name;
  final double price;

  /// The name of a drawing in `assets/images/`, without `.webp`.
  final String image;
}
