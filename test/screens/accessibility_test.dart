// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/main.dart';
import 'package:popseat/menu.dart';

import '../helpers.dart';

/// Opens each screen in turn and calls [check] on it.
Future<void> visitScreens(
  WidgetTester tester,
  Future<void> Function(String screen) check,
) async {
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
  await check('seat number');
  await tapText(tester, 'Settings');
  await check('settings');
  await tester.pageBack();
  await tester.pumpAndSettle();

  await openDashboard(tester);
  await check('combos');
  await tapText(tester, 'Drinks');
  await check('drinks');
  await tapTooltip(tester, 'Search');
  await tester.enterText(find.byType(TextField), 'tea');
  await tester.pumpAndSettle();
  await check('search');
  await tapText(tester, 'Iced Tea');
  await check('product');
  await tester.pageBack();
  await tester.pumpAndSettle();
  await tester.pageBack();
  await tester.pumpAndSettle();
  cart.add(menu.value.products.first, 2);
  await tester.pumpAndSettle();
  await tapTooltip(tester, 'Cart');
  await check('cart');
}

void main() {
  for (final theme in ['light', 'dark']) {
    testWidgets('$theme screens are readable and easy to tap', (tester) async {
      await tester.runAsync(() => resetApp(saved: {'theme': theme}));
      final semantics = tester.ensureSemantics();
      await visitScreens(tester, (screen) async {
        for (final guideline in [
          textContrastGuideline,
          androidTapTargetGuideline,
          labeledTapTargetGuideline,
        ]) {
          await expectLater(
            tester,
            meetsGuideline(guideline),
            reason: '$screen, $theme',
          );
        }
      });
      semantics.dispose();
    });
  }

  testWidgets('the cart button says what it is', (tester) async {
    await tester.runAsync(resetApp);
    final semantics = tester.ensureSemantics();
    await openDashboard(tester);
    cart.add(menu.value.products.first, 1);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Cart, 1 item'), findsOneWidget);
    cart.add(menu.value.products.first, 4);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Cart, 5 items'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the end of Settings is above the navigation bar', (
    tester,
  ) async {
    await tester.runAsync(resetApp);
    tester.view.padding = const FakeViewPadding(bottom: 144);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tapText(tester, 'Settings');
    final last = find.text('Report a problem');
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final bar = 144 / tester.view.devicePixelRatio;
    expect(tester.getRect(last).bottom, lessThan(screen.height - bar));
  });

  testWidgets('screens fit a small phone with large text', (tester) async {
    await tester.runAsync(resetApp);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await visitScreens(tester, (screen) async {
      expect(tester.takeException(), isNull, reason: screen);
    });
  });
}
