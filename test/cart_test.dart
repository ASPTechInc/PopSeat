// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/src/shared/product.dart';

void main() {
  const coffee = Product(name: 'Coffee', price: 11.2, image: 'coffee');
  const cake = Product(name: 'Cake', price: 4.5, image: 'cake');
  late Cart cart;

  setUp(() => cart = Cart());

  test('starts empty', () {
    expect(cart.isEmpty, isTrue);
    expect(cart.count, 0);
    expect(cart.total, 0);
  });

  test('multiplies prices by quantities', () {
    cart
      ..add(coffee, 2)
      ..add(cake, 1);
    expect(cart.count, 3);
    expect(cart.total, closeTo(26.9, 0.001));
  });

  test('puts the same product on one line', () {
    cart
      ..add(coffee, 1)
      ..add(cake, 1)
      ..add(coffee, 2);
    expect(cart.items.map((item) => item.product.name), ['Coffee', 'Cake']);
    expect(cart.items.first.quantity, 3);
  });

  test('stops at the largest quantity the server accepts', () {
    cart
      ..add(coffee, maxQuantity)
      ..add(coffee, 5);
    expect(cart.items.single.quantity, maxQuantity);
  });

  test('a quantity of 0 removes the product', () {
    cart
      ..add(coffee, 2)
      ..setQuantity(coffee, 0);
    expect(cart.isEmpty, isTrue);
  });

  test('keeps the order key until the cart or the seat changes', () {
    cart.add(coffee, 1);
    final key = cart.orderKey('A12');
    expect(key, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(cart.orderKey('A12'), key);

    final keys = {key, cart.orderKey('B7')};
    cart.setQuantity(coffee, 2);
    keys.add(cart.orderKey('B7'));
    cart.clear();
    keys.add(cart.orderKey('B7'));
    expect(keys, hasLength(4), reason: 'every order has a separate key');
  });

  test('tells listeners about every change', () {
    var changes = 0;
    cart
      ..addListener(() => changes++)
      ..add(coffee, 1)
      ..setQuantity(coffee, 4)
      ..clear();
    expect(changes, 3);
  });
}
