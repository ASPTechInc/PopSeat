// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:popseat/menu.dart';

import 'helpers.dart';

void main() {
  group('the sample menu', () {
    final sample = Menu.parse(
      File('server/pb_hooks/menu.json').readAsStringSync(),
    );

    test('fills every tab', () {
      for (final tab in MenuTab.values) {
        expect(sample.inTab(tab), isNotEmpty, reason: tab.name);
      }
    });

    test('has a price and a drawing for every product', () {
      for (final product in sample.products) {
        expect(product.price, greaterThan(0), reason: product.name);
        final drawing = File('assets/images/${product.image}.webp');
        expect(drawing.existsSync(), isTrue, reason: product.name);
      }
    });

    test('uses every bundled drawing', () {
      final used = {for (final product in sample.products) product.image};
      final bundled = {
        for (final file in Directory('assets/images').listSync())
          file.uri.pathSegments.last.replaceAll('.webp', ''),
      }..remove('background');
      expect(bundled.difference(used), isEmpty);
    });

    test('search ignores case and word order', () {
      final names = sample.search('  DRINK hot ').map((p) => p.name);
      expect(names, contains('Hot Dog, Fries & Drink'));
      expect(names, isNot(contains('Hot Dog & Fries')));
      expect(sample.search('  '), isEmpty);
      expect(sample.search('no such snack'), isEmpty);
    });
  });

  group('a menu from a server', () {
    Menu parse(Map<String, Object?> changes) =>
        Menu.parse(jsonEncode({...smallMenu, ...changes}));

    test('sets the currency and website', () {
      final menu = parse({});
      expect(menu.formatPrice(4.5), '4.50 €');
      expect(menu.website, Uri.parse('https://cinema.example.com/'));
    });

    test('opens only https websites', () {
      expect(parse({'website': 'javascript:alert(1)'}).website, isNull);
      expect(parse({'website': 'http://example.com'}).website, isNull);
      expect(parse({'website': null}).website, isNull);
    });

    test('is rejected when it is empty, repeated or malformed', () {
      Map<String, Object> section(List<Map<String, Object>> items) => {
        'tab': 'combos',
        'title': 'Test',
        'items': items,
      };
      final nachos = {'name': 'Nachos', 'price': 1};
      expect(() => parse({'sections': <Object>[]}), throwsFormatException);
      expect(
        () => parse({
          'sections': [
            section([nachos, nachos]),
          ],
        }),
        throwsFormatException,
      );
      expect(
        () => parse({
          'sections': [
            section([
              {'name': 'Nachos', 'price': -1},
            ]),
          ],
        }),
        throwsFormatException,
      );
      expect(() => Menu.parse('[]'), throwsA(isA<TypeError>()));
      expect(() => Menu.parse('<html>'), throwsFormatException);
    });
  });
}
