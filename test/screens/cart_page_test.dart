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
import 'package:popseat/menu.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/src/screens/cart.dart';
import 'package:popseat/src/screens/dashboard.dart';

import '../helpers.dart';

void main() {
  setUp(() => resetApp(saved: {'order_server': testServer}));

  Future<void> openCart(WidgetTester tester) async {
    await openDashboard(tester);
    final coffee = menu.value.search('coffee').single;
    final cake = menu.value.search('cake slice').single;
    cart
      ..add(coffee, 2)
      ..add(cake, 1);
    await tapTooltip(tester, 'Cart');
  }

  testWidgets('says when it is empty', (tester) async {
    await openDashboard(tester);
    await tapTooltip(tester, 'Cart');
    expect(find.text('Your cart is empty.'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('shows prices and changes and removes products', (tester) async {
    await openCart(tester);
    expect(find.text('22.40 ¥'), findsOneWidget);
    expect(find.text('26.90 ¥'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase').first);
    await tester.pump();
    expect(find.text('38.10 ¥'), findsOneWidget);

    await tapTooltip(tester, 'Remove Coffee');
    expect(find.text('Coffee'), findsNothing);
    expect(find.text('4.50 ¥'), findsNWidgets(2)); // The line and the total

    await tapTooltip(tester, 'Remove Cake Slice');
    expect(find.text('Your cart is empty.'), findsOneWidget);
  });

  testWidgets('a successful checkout empties it', (tester) async {
    OrderServer.client = MockClient(
      (request) async => request.method == 'POST'
          ? jsonReply({'id': 'abc', 'total': 30}, 201)
          : http.Response('', 404),
    );
    await openCart(tester);
    await tapText(tester, 'Checkout');

    // The total comes from the server, not from the application
    expect(find.text('Order placed: 30.00 ¥'), findsOneWidget);
    expect(find.byType(Dashboard), findsOneWidget);
    expect(cart.isEmpty, isTrue);
  });

  testWidgets('a failed checkout keeps it', (tester) async {
    await openCart(tester);
    await tapText(tester, 'Checkout');
    expect(find.textContaining('was not confirmed'), findsOneWidget);
    expect(cart.count, 3);
    expect(find.text('Checkout'), findsOneWidget);
  });

  testWidgets('can be tried again after a certificate error', (tester) async {
    OrderServer.client = MockClient(
      (_) async => throw const HandshakeException('expired'),
    );
    await openCart(tester);
    await tapText(tester, 'Checkout');
    expect(find.textContaining('was not confirmed'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
    expect(cart.count, 3);
  });

  testWidgets('trying again after a lost reply repeats the same order', (
    tester,
  ) async {
    final keys = <Object?>[];
    OrderServer.client = MockClient((request) async {
      if (request.method != 'POST') return http.Response('', 404);
      keys.add((jsonDecode(request.body) as Map<String, dynamic>)['key']);
      if (keys.length == 1) throw http.ClientException('Connection lost');
      return jsonReply({'total': 26.9});
    });
    await openCart(tester);
    await tapText(tester, 'Checkout');
    // The message covers the button for a few seconds
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // Also when the page was closed in between
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapTooltip(tester, 'Cart');
    await tapText(tester, 'Checkout');

    expect(keys, hasLength(2));
    expect(keys.first, isNotNull);
    expect(keys.first, keys.last);
    expect(cart.isEmpty, isTrue);
  });

  testWidgets('is emptied if the user leaves while the order is sent', (
    tester,
  ) async {
    final answer = Completer<http.Response>();
    OrderServer.client = MockClient(
      (request) => request.method == 'POST'
          ? answer.future
          : Future.value(http.Response('', 404)),
    );
    await openCart(tester);
    await tester.tap(find.text('Checkout'));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(cart.count, 3);

    answer.complete(jsonReply({'total': 30}, 201));
    await tester.pumpAndSettle();
    expect(cart.isEmpty, isTrue);
    expect(find.byType(Dashboard), findsOneWidget);
  });

  testWidgets('an order is sent only once', (tester) async {
    final answer = Completer<http.Response>();
    var orders = 0;
    OrderServer.client = MockClient((request) {
      if (request.method != 'POST') return Future.value(http.Response('', 404));
      orders++;
      return answer.future;
    });
    await openCart(tester);
    await tester.tap(find.text('Checkout'));
    await tester.pump();
    await tester.tap(find.text('Sending…'));
    await tester.pump();
    answer.complete(jsonReply({'total': 30}, 201));
    await tester.pumpAndSettle();
    expect(orders, 1);
  });

  testWidgets('checkout needs an order server', (tester) async {
    await tester.runAsync(resetApp);
    await openCart(tester);
    await tapText(tester, 'Checkout');
    expect(find.textContaining('Add an order server'), findsOneWidget);
    expect(find.byType(CartPage), findsOneWidget);
    expect(cart.count, 3);
  });
}
