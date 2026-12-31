// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Project imports:
import 'package:popseat/src/shared/product.dart';

/// The dashboard tab that shows a section.
enum MenuTab { combos, sweets, drinks }

class MenuSection {
  const MenuSection(this.tab, this.title, this.products);

  final MenuTab tab;
  final String title;
  final List<Product> products;
}

/// What a cinema sells. See `server/pb_hooks/menu.json` for the format.
class Menu {
  const Menu({required this.currency, required this.sections, this.website});

  /// Throws a [FormatException] or [TypeError] if [source] is not a menu.
  factory Menu.parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final website = Uri.tryParse(json['website'] as String? ?? '');
    final menu = Menu(
      currency: json['currency'] as String,
      // The address comes from a server, so links such as javascript: and
      // plain http are ignored
      website: website != null && website.isScheme('https') ? website : null,
      sections: [
        for (final section
            in (json['sections'] as List).cast<Map<String, dynamic>>())
          MenuSection(
            MenuTab.values.byName(section['tab'] as String),
            section['title'] as String,
            [
              for (final item
                  in (section['items'] as List).cast<Map<String, dynamic>>())
                Product.fromJson(item),
            ],
          ),
      ],
    );
    // The cart and the order server tell products apart by name
    final names = menu.products.map((product) => product.name).toList();
    if (names.isEmpty || names.toSet().length != names.length) {
      throw const FormatException('The menu needs products with unique names');
    }
    return menu;
  }

  final String currency;
  final List<MenuSection> sections;

  /// The cinema's website, opened by the Showtime tab.
  final Uri? website;

  Iterable<Product> get products =>
      sections.expand((section) => section.products);

  Iterable<MenuSection> inTab(MenuTab tab) =>
      sections.where((section) => section.tab == tab);

  /// Finds products whose name has every word of [query], in any order.
  List<Product> search(String query) {
    final words = query.toLowerCase().split(' ')..removeWhere((w) => w.isEmpty);
    if (words.isEmpty) return const [];
    return [
      for (final product in products)
        if (words.every(product.name.toLowerCase().contains)) product,
    ];
  }

  String formatPrice(double price) => '${price.toStringAsFixed(2)} $currency';
}

/// The menu in use: the bundled sample or the one from the order server.
final ValueNotifier<Menu> menu = ValueNotifier(
  const Menu(currency: '', sections: []),
);

Future<void> loadSampleMenu() async {
  menu.value = Menu.parse(
    await rootBundle.loadString('server/pb_hooks/menu.json'),
  );
}
