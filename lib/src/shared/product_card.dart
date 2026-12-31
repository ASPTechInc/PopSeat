// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/menu.dart';
import 'package:popseat/src/screens/product_page.dart';
import 'package:popseat/src/shared/product.dart';
import 'package:popseat/src/shared/styles.dart';

/// A product's drawing. Screen readers skip it: the name is always next to it.
class ProductImage extends StatelessWidget {
  const ProductImage(this.product, {required this.size, super.key});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/${product.image}.webp',
      width: size,
      height: size,
      excludeFromSemantics: true,
      // A cinema's own menu can name a drawing this application does not have
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.fastfood, size: size * 0.7),
    );
  }
}

/// Shows a product in the menu. A tap opens its page.
class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key});

  static const double width = 160;

  final Product product;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openProduct(context, product),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Hero(
                    tag: product.name,
                    child: ProductImage(product, size: 96),
                  ),
                ),
                const SizedBox(height: 8),
                Text(product.name, style: foodNameText),
                Text(menu.value.formatPrice(product.price), style: priceText),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> openProduct(BuildContext context, Product product) {
  return Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (context) => ProductPage(product)),
  );
}
