// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/src/shared/message.dart';
import 'package:popseat/src/shared/product.dart';
import 'package:popseat/src/shared/product_card.dart';
import 'package:popseat/src/shared/quantity_picker.dart';
import 'package:popseat/src/shared/star_rating.dart';
import 'package:popseat/src/shared/styles.dart';

/// Shows one product, with its quantity and an Add to Cart button.
class ProductPage extends StatefulWidget {
  const ProductPage(this.product, {super.key});

  final Product product;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  // Only shown on this page. It is not saved or sent.
  int _rating = 4;
  int _quantity = 1;

  void _addToCart() {
    cart.add(widget.product, _quantity);
    showMessage(context, 'Added to your cart.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
              child: Column(
                children: <Widget>[
                  Hero(
                    tag: product.name,
                    child: ProductImage(product, size: 220),
                  ),
                  const SizedBox(height: 16),
                  Text(product.name, style: h4, textAlign: TextAlign.center),
                  Text(menu.value.formatPrice(product.price), style: h3),
                  const SizedBox(height: 8),
                  StarRating(
                    rating: _rating,
                    onChanged: (rating) => setState(() => _rating = rating),
                  ),
                  const SizedBox(height: 24),
                  const Text('Quantity', style: h6),
                  const SizedBox(height: 8),
                  QuantityPicker(
                    quantity: _quantity,
                    onChanged: (quantity) =>
                        setState(() => _quantity = quantity),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _addToCart,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Add to Cart'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
