// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/src/shared/product.dart';

import 'helpers.dart';

void main() {
  const server = OrderServer(testServer);
  const items = [
    CartItem(Product(name: 'Coffee', price: 11.2, image: 'coffee'), 2),
  ];

  void reply(FutureOr<http.Response> Function(http.Request) handler) {
    OrderServer.client = MockClient((request) async => handler(request));
  }

  group('placing an order', () {
    test('sends the seat, names and quantities, but no prices', () async {
      late http.Request sent;
      reply((request) {
        sent = request;
        return jsonReply({'id': 'abc', 'total': 22.4}, 201);
      });

      expect(await server.placeOrder('A12', items, key: 'k1'), 22.4);
      expect(sent.method, 'POST');
      expect(sent.url.toString(), '$testServer/api/cinema/orders');
      expect(jsonDecode(sent.body), {
        'key': 'k1',
        'seat': 'A12',
        'items': [
          {'name': 'Coffee', 'quantity': 2},
        ],
      });
    });

    test('accepts an order that the server already had', () async {
      reply((_) => jsonReply({'id': 'abc', 'total': 22.4}));
      expect(await server.placeOrder('A12', items, key: 'k1'), 22.4);
    });

    test('fails without an error when the server is unusable', () async {
      final replies = <String, http.Response Function()>{
        'refused': () => jsonReply({}, 400),
        'too many orders': () => jsonReply({}, 429),
        'offline': () => throw http.ClientException('offline'),
        'bad certificate': () => throw const HandshakeException('expired'),
        'another site': () => http.Response('<html>', 201),
        'no total': () => jsonReply({'id': 'abc'}, 201),
        'a list': () => jsonReply([], 201),
      };
      for (final MapEntry(key: name, value: response) in replies.entries) {
        reply((_) => response());
        expect(
          await server.placeOrder('A12', items, key: 'k1'),
          isNull,
          reason: name,
        );
      }
    });

    testWidgets('gives up on a server that does not answer', (tester) async {
      OrderServer.client = MockClient((_) => Completer<http.Response>().future);
      Object? result = 'waiting';
      unawaited(
        server
            .placeOrder('A12', items, key: 'k1')
            .then((total) => result = total),
      );
      await tester.pump(const Duration(seconds: 21));
      expect(result, isNull);
    });
  });

  group('getting the menu', () {
    test('returns the menu of the cinema', () async {
      reply((request) {
        expect(request.url.toString(), '$testServer/api/cinema/menu');
        return jsonReply(smallMenu);
      });
      final menu = await server.fetchMenu();
      expect(menu!.products.single.name, 'Nachos');
      expect(menu.currency, '€');
    });

    test('returns nothing for replies that are not a menu', () async {
      final replies = <http.Response Function()>[
        () => http.Response('Not found', 404),
        () => http.Response('<html>', 200),
        () => jsonReply([]),
        () => jsonReply({'sections': 3}),
        () => jsonReply({
          'currency': '€',
          'sections': [
            {'tab': 'unknown', 'title': '', 'items': <Object>[]},
          ],
        }),
        () => throw http.ClientException('offline'),
        () => throw const HandshakeException('expired'),
      ];
      for (final (index, response) in replies.indexed) {
        reply((_) => response());
        expect(await server.fetchMenu(), isNull, reason: 'reply $index');
      }
    });

    testWidgets('gives up on a server that does not answer', (tester) async {
      OrderServer.client = MockClient((_) => Completer<http.Response>().future);
      Object? result = 'waiting';
      unawaited(server.fetchMenu().then((menu) => result = menu));
      await tester.pump(const Duration(seconds: 21));
      expect(result, isNull);
    });
  });
}
