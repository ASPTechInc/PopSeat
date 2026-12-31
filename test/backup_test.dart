// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/backup.dart';
import 'package:popseat/cart.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/settings.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(resetApp);

  Uint8List changed(Map<String, Object?> changes) => utf8.encode(
    jsonEncode({
      ...jsonDecode(utf8.decode(Backup.create())) as Map<String, dynamic>,
      ...changes,
    }),
  );

  test('brings back the settings and the cart', () async {
    await settings.setServer(testServer);
    await settings.setThemeMode(ThemeMode.dark);
    cart.add(menu.value.search('coffee').single, 3);
    final backup = Backup.create();

    await settings.setServer('');
    await settings.setThemeMode(ThemeMode.light);
    cart
      ..clear()
      ..add(menu.value.search('doughnut').single, 1);
    await Backup.restore(backup);

    expect(settings.server, testServer);
    expect(settings.themeMode, ThemeMode.dark);
    expect(cart.items.single.product.name, 'Coffee');
    expect(cart.items.single.quantity, 3);
    expect(cart.total, closeTo(33.6, 0.001));
  });

  test('is named after the day and does not hold the seat number', () {
    expect(
      Backup.fileName(DateTime(2026, 12, 31)),
      'popseat-2026-12-31.backup',
    );
    expect(utf8.decode(Backup.create()), isNot(contains('seat"')));
  });

  test('refuses bad files and changes nothing', () async {
    cart.add(menu.value.products.first, 2);
    final bad = {
      'empty': Uint8List(0),
      'not text': Uint8List.fromList([0xff, 0xfe, 0]),
      'another file': utf8.encode('{"format": "other", "version": 1}'),
      'a list': utf8.encode('[]'),
      'unencrypted server': changed({'orderServer': 'http://example.com'}),
      'unknown theme': changed({'theme': 'purple'}),
      'no cart': changed({'cart': null}),
      'bad product': changed({
        'cart': [
          {'name': 'Coffee', 'price': -1, 'quantity': 1},
        ],
      }),
      'too large': Uint8List(Backup.maxBytes + 1),
    };
    for (final MapEntry(key: name, value: bytes) in bad.entries) {
      await expectLater(
        Backup.restore(bytes),
        throwsA(isA<InvalidBackup>()),
        reason: name,
      );
    }
    await expectLater(
      Backup.restore(changed({'version': 2})),
      throwsA(isA<NewerBackup>()),
    );
    expect(cart.count, 2);
    expect(settings.themeMode, ThemeMode.system);
  });

  test('limits quantities like the rest of the application', () async {
    await Backup.restore(
      changed({
        'cart': [
          {'name': 'Coffee', 'price': 1, 'quantity': 5000},
          {'name': 'Tea', 'price': 1, 'quantity': -3},
        ],
      }),
    );
    expect(cart.items.single.quantity, maxQuantity);
  });
}
