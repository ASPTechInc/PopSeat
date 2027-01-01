// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/main.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/src/screens/dashboard.dart';
import 'package:popseat/src/screens/home_page.dart';
import 'package:popseat/src/screens/product_page.dart';
import 'package:popseat/src/screens/settings_page.dart';

import '../helpers.dart';

void main() {
  setUp(resetApp);

  group('the seat number', () {
    testWidgets('must have two characters', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.enterText(find.byType(TextField), ' A ');
      await tapText(tester, 'Continue');

      expect(find.textContaining('Enter the seat number'), findsOneWidget);
      expect(find.byType(HomePage), findsOneWidget);
      expect(seatNumber, isEmpty);
    });

    testWidgets('is shown above the menu', (tester) async {
      await openDashboard(tester);
      expect(find.byType(Dashboard), findsOneWidget);
      expect(find.text('Seat A12'), findsOneWidget);
    });

    testWidgets('can be sent with the keyboard', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.enterText(find.byType(TextField), ' B7 ');
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      expect(seatNumber, 'B7');
    });
  });

  testWidgets('the tabs show their products', (tester) async {
    await openDashboard(tester);
    expect(find.text('Jumbo Popcorn'), findsOneWidget);

    await tapText(tester, 'Sweets');
    expect(find.text('Cheese Puffs'), findsOneWidget);

    await tapText(tester, 'Drinks');
    expect(find.text('Iced Tea'), findsOneWidget);
    expect(find.text('Cheese Puffs'), findsNothing);
  });

  group('Showtime', () {
    late FakeLauncher launcher;
    setUp(() => UrlLauncherPlatform.instance = launcher = FakeLauncher());

    testWidgets('opens the website and keeps the tab', (tester) async {
      await openDashboard(tester);
      await tapText(tester, 'Showtime');
      expect(launcher.opened, ['https://studio.blender.org/films/']);
      expect(find.text('Jumbo Popcorn'), findsOneWidget);
    });

    testWidgets('says when the website cannot be opened', (tester) async {
      launcher.works = false;
      await openDashboard(tester);
      await tapText(tester, 'Showtime');
      expect(find.textContaining('Could not open'), findsOneWidget);
    });

    testWidgets('says when there is no browser', (tester) async {
      launcher.error = PlatformException(code: 'ACTIVITY_NOT_FOUND');
      await openDashboard(tester);
      await tapText(tester, 'Showtime');
      expect(find.textContaining('Could not open'), findsOneWidget);
    });
  });

  group('the menu of a cinema', () {
    setUp(() => resetApp(saved: {'order_server': testServer}));

    testWidgets('replaces the sample', (tester) async {
      OrderServer.client = MockClient((_) async => jsonReply(smallMenu));
      await openDashboard(tester);
      expect(find.text('Specials'), findsOneWidget);
      expect(find.text('€4.50'), findsOneWidget);
      expect(find.text('Jumbo Popcorn'), findsNothing);
      // Its drawing is not in the application, so an icon is shown instead
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      expect(tester.takeException(), isNull);
    });

    testWidgets('is not needed when offline', (tester) async {
      await openDashboard(tester);
      expect(find.text('Jumbo Popcorn'), findsOneWidget);
    });
  });

  group('search', () {
    testWidgets('finds products from every tab', (tester) async {
      await openDashboard(tester);
      await tapTooltip(tester, 'Search');
      await tester.enterText(find.byType(TextField), 'iced');
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNWidgets(3));

      await tapText(tester, 'Iced Green Tea');
      expect(find.byType(ProductPage), findsOneWidget);
    });

    testWidgets('says when nothing matches', (tester) async {
      await openDashboard(tester);
      await tapTooltip(tester, 'Search');
      expect(find.text('Nothing found.'), findsNothing);
      await tester.enterText(find.byType(TextField), 'sushi');
      await tester.pumpAndSettle();
      expect(find.text('Nothing found.'), findsOneWidget);
    });
  });

  testWidgets('Settings opens from the menu', (tester) async {
    await openDashboard(tester);
    await tapTooltip(tester, 'Settings');
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  group('the product page', () {
    testWidgets('adds the chosen quantity to the cart', (tester) async {
      await openDashboard(tester);
      await tapText(tester, 'Jumbo Popcorn');
      await tapTooltip(tester, 'Decrease'); // Off at 1
      expect(find.text('1'), findsOneWidget);
      await tapTooltip(tester, 'Increase');
      await tapTooltip(tester, 'Increase');
      await tapTooltip(tester, 'Decrease');
      await tapText(tester, 'Add to Cart');

      expect(find.byType(Dashboard), findsOneWidget);
      expect(find.text('Added to your cart.'), findsOneWidget);
      expect(cart.items.single.quantity, 2);
      expect(
        find.descendant(of: find.byType(Badge), matching: find.text('2')),
        findsOneWidget,
      );
    });

    testWidgets('changes the star rating', (tester) async {
      await openDashboard(tester);
      await tapText(tester, 'Jumbo Popcorn');
      expect(find.byIcon(Icons.star), findsNWidgets(4));
      await tapTooltip(tester, 'Rate 2 out of 5');
      expect(find.byIcon(Icons.star), findsNWidgets(2));
    });
  });
}
