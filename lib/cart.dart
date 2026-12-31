// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:popseat/src/shared/product.dart';

/// The most of one product the order server accepts in an order.
const int maxQuantity = 20;

class CartItem {
  const CartItem(this.product, this.quantity);

  final Product product;
  final int quantity;

  double get subtotal => product.price * quantity;
}

/// The chosen products, one line per product. Kept in memory only.
class Cart extends ChangeNotifier {
  /// By product name, which is also how the order server identifies products.
  final Map<String, CartItem> _items = {};

  String? _orderKey;
  String? _orderSeat;

  /// A random key that lets the order server recognise a repeated order.
  ///
  /// It stays the same until the cart or the seat changes, so trying again
  /// after a lost reply cannot place the order twice.
  String orderKey(String seat) {
    if (_orderKey == null || _orderSeat != seat) {
      final random = Random.secure();
      _orderSeat = seat;
      _orderKey = [
        for (var i = 0; i < 16; i++)
          random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ].join();
    }
    return _orderKey!;
  }

  List<CartItem> get items => List.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;

  /// The number of units, shown on the cart button.
  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get total => _items.values.fold(0, (sum, item) => sum + item.subtotal);

  void add(Product product, int quantity) {
    final current = _items[product.name]?.quantity ?? 0;
    setQuantity(product, current + quantity);
  }

  /// Removes the product when [quantity] is 0 or less.
  void setQuantity(Product product, int quantity) {
    if (quantity < 1) {
      _items.remove(product.name);
    } else {
      _items[product.name] = CartItem(product, quantity.clamp(1, maxQuantity));
    }
    _changed();
  }

  void _changed() {
    _orderKey = null; // What is in the cart now is a different order
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _changed();
  }
}

final Cart cart = Cart();
