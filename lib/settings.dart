// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Package imports:
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The choices saved on the device.
class Settings extends ChangeNotifier {
  static const String _serverKey = 'order_server';
  static const String _themeKey = 'theme';

  /// The address set with `--dart-define=ORDER_SERVER=...`, used until the user
  /// saves another one. Empty: no ordering.
  static const String defaultServer = String.fromEnvironment('ORDER_SERVER');

  String _server = defaultServer;
  ThemeMode _themeMode = ThemeMode.system;

  String get server => _server;
  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    final saved = await SharedPreferences.getInstance();
    _server = saved.getString(_serverKey) ?? defaultServer;
    _themeMode =
        ThemeMode.values.asNameMap()[saved.getString(_themeKey)] ??
        ThemeMode.system;
    notifyListeners();
  }

  Future<void> setServer(String address) async {
    // Change the application straight away and save afterwards
    _server = address;
    notifyListeners();
    final saved = await SharedPreferences.getInstance();
    await saved.setString(_serverKey, address);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final saved = await SharedPreferences.getInstance();
    await saved.setString(_themeKey, mode.name);
  }

  /// Tidies an address typed by the user or returns null if it is not usable.
  ///
  /// Orders must be encrypted, so plain HTTP works only for a server on the
  /// same computer (10.0.2.2 is that computer, seen from an Android emulator).
  static String? cleanAddress(String text) {
    var address = text.trim();
    if (address.isEmpty) return '';
    if (address.contains(RegExp(r'\s'))) return null;
    if (!address.contains('://')) address = 'https://$address';
    final uri = Uri.tryParse(address);
    // A name before the host can disguise it: https://cinema.com@evil.example
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;
    const local = {'localhost', '127.0.0.1', '10.0.2.2'};
    final allowed =
        uri.isScheme('https') ||
        (uri.isScheme('http') && local.contains(uri.host));
    // The origin leaves out any path, such as /_/ copied from the dashboard
    return allowed ? uri.origin : null;
  }
}

final Settings settings = Settings();
