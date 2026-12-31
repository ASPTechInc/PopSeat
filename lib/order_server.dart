// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/menu.dart';

/// Talks to the order server in `server/`.
///
/// The application can only read the menu and create orders. Reading orders
/// needs a staff account.
class OrderServer {
  const OrderServer(this.address);

  /// Such as `https://orders.example.com`.
  final String address;

  /// Replaced in tests.
  static http.Client client = http.Client();

  static const Duration _timeout = Duration(seconds: 20);

  // Saved addresses have no path: see Settings.cleanAddress
  Uri _uri(String path) => Uri.parse(address).replace(path: path);

  /// Returns the cinema's menu or null if the server has no usable menu.
  Future<Menu?> fetchMenu() async {
    try {
      final response = await client
          .get(_uri('/api/cinema/menu'))
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      // Not response.body, which reads replies without a charset as Latin-1
      // and would garble currency signs
      return Menu.parse(utf8.decode(response.bodyBytes));
    } on http.ClientException {
      return null;
    } on TimeoutException {
      return null;
    } on IOException {
      return null; // Such as a certificate that is not valid
    } on FormatException {
      return null;
    } on ArgumentError {
      return null; // An unknown tab name
    } on TypeError {
      return null; // JSON, but not a menu
    }
  }

  /// Places an order and returns the total set by the server or null if the
  /// order was not confirmed.
  ///
  /// Repeating an order with the same [key] is safe: the server saves it once.
  Future<double?> placeOrder(
    String seat,
    List<CartItem> items, {
    required String key,
  }) async {
    // No prices: the server looks them up in its menu
    final body = {
      'key': key,
      'seat': seat,
      'items': [
        for (final item in items)
          {'name': item.product.name, 'quantity': item.quantity},
      ],
    };
    try {
      final response = await client
          .post(
            _uri('/api/cinema/orders'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      // 201 is a new order, 200 one that the server already had
      if (response.statusCode != 201 && response.statusCode != 200) return null;
      final reply = jsonDecode(response.body) as Map<String, dynamic>;
      return (reply['total'] as num).toDouble();
    } on http.ClientException {
      return null;
    } on TimeoutException {
      return null;
    } on IOException {
      return null; // Such as a certificate that is not valid
    } on FormatException {
      return null; // Not an order server
    } on TypeError {
      return null; // JSON, but without a total
    }
  }
}
