// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Opens every screen in turn with example data, for
// scripts/take_screenshots.sh. It is not part of the application.

// Package imports:
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/main.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/settings.dart';
import 'package:popseat/updater/update_settings.dart';
import 'package:popseat/updater/updater.dart';

import 'screenshot_helpers.dart';

/// What to do on the first screen, by the name of the picture.
final _screens = <String, Future<void> Function()>{
  'seat-number': () async {},
  'combos': _openMenu,
  'sweets': () async {
    await _openMenu();
    await tapText('Sweets');
  },
  'drinks': () async {
    await _openMenu();
    await tapText('Drinks');
  },
  'search': () async {
    await _openMenu();
    await tapTooltip('Search');
    await enterText('tea');
  },
  'product': () async {
    await _openMenu();
    await tapText('Jumbo Popcorn, Drink & Nuggets');
  },
  'cart': () async {
    await _openMenu();
    _fillCart();
    await tapTooltip('Cart');
  },
  'settings': () => tapText('Settings'),
  'about': () async {
    await tapText('Settings');
    await scrollDown();
  },
  'whats-new': () async {
    await tapText('Settings');
    await tapText("What's new");
  },
  'privacy': () async {
    await tapText('Settings');
    await tapText('Privacy policy');
  },
};

Future<void> _openMenu() async {
  await enterText('A12');
  await tapText('Continue');
}

void _fillCart() {
  const quantities = {
    'Jumbo Popcorn, Drink & Nuggets': 2,
    'Cake Slice': 1,
    'Bottled Cola': 2,
  };
  for (final MapEntry(key: name, value: quantity) in quantities.entries) {
    final product = menu.value.products.firstWhere((p) => p.name == name);
    cart.add(product, quantity);
  }
}

Future<void> main() => runScreenshots(() async {
  await loadSampleMenu();
  updater = Updater(await SharedPreferences.getInstance());
  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    await settings.setThemeMode(theme);
    for (final MapEntry(key: name, value: prepare) in _screens.entries) {
      cart.clear();
      await open(const MyApp());
      await prepare();
      await takePicture('${theme.name}-theme/$name-screen-${theme.name}');
    }
  }
});
