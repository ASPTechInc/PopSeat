// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:popseat/settings.dart';

void main() {
  test('starts without a server and follows the system theme', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = Settings();
    await settings.load();
    expect(settings.server, isEmpty);
    expect(settings.themeMode, ThemeMode.system);
  });

  test('remembers choices after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final before = Settings();
    await before.setServer('https://orders.example.com');
    await before.setThemeMode(ThemeMode.dark);

    final after = Settings();
    await after.load();
    expect(after.server, 'https://orders.example.com');
    expect(after.themeMode, ThemeMode.dark);
  });

  test('ignores an unknown saved theme', () async {
    SharedPreferences.setMockInitialValues({'theme': 'purple'});
    final settings = Settings();
    await settings.load();
    expect(settings.themeMode, ThemeMode.system);
  });

  test('tidies server addresses and refuses unencrypted ones', () {
    const cases = {
      '': '',
      '  ': '',
      'orders.example.com': 'https://orders.example.com',
      ' https://orders.example.com/ ': 'https://orders.example.com',
      'https://orders.example.com:8443/a?b': 'https://orders.example.com:8443',
      'http://10.0.2.2:8090': 'http://10.0.2.2:8090',
      'http://localhost:8090': 'http://localhost:8090',
      'http://orders.example.com': null,
      'http://localhost.example.com': null,
      'https://user:secret@example.com': null,
      'ftp://example.com': null,
      'https://': null,
      'not an address': null,
    };
    for (final MapEntry(key: typed, value: expected) in cases.entries) {
      expect(Settings.cleanAddress(typed), expected, reason: '"$typed"');
    }
  });
}
