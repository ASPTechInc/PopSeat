// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:material_ui/material_ui.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/settings.dart';
import 'package:popseat/src/shared/product.dart';

/// The file is not a backup of this application or it is damaged.
class InvalidBackup implements Exception {
  const InvalidBackup();
}

/// The backup was made by a newer version of the application.
class NewerBackup implements Exception {
  const NewerBackup();
}

/// Reads and writes `.backup` files: JSON with the settings and the cart.
/// See `docs/DEVELOPER_NOTES.md` for the format.
abstract class Backup {
  static const String _format = 'popseat-backup';
  static const int _version = 1;

  /// Far more than a real backup needs. Stops a huge file filling the memory.
  static const int maxBytes = 1024 * 1024;

  static String fileName(DateTime now) =>
      'popseat-${now.toIso8601String().substring(0, 10)}.backup';

  static Uint8List create({DateTime? now}) => utf8.encode(
    const JsonEncoder.withIndent('  ').convert({
      'format': _format,
      'version': _version,
      'createdAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'orderServer': settings.server,
      'theme': settings.themeMode.name,
      'cart': [
        for (final CartItem(:product, :quantity) in cart.items)
          {
            'name': product.name,
            'price': product.price,
            'image': product.image,
            'quantity': quantity,
          },
      ],
    }),
  );

  /// Replaces the settings and the cart with those in [bytes].
  ///
  /// The whole file is checked first. If anything is wrong, this throws
  /// [InvalidBackup] or [NewerBackup] and changes nothing.
  static Future<void> restore(Uint8List bytes) async {
    if (bytes.length > maxBytes) throw const InvalidBackup();
    final String server;
    final ThemeMode theme;
    final List<CartItem> items;
    try {
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      if (json['format'] != _format) throw const InvalidBackup();
      if (json['version'] as int > _version) throw const NewerBackup();
      // Checked like an address typed by the user
      server = Settings.cleanAddress(json['orderServer'] as String)!;
      theme = ThemeMode.values.byName(json['theme'] as String);
      items = [
        for (final item in (json['cart'] as List).cast<Map<String, dynamic>>())
          CartItem(Product.fromJson(item), item['quantity'] as int),
      ];
    } on FormatException {
      throw const InvalidBackup();
    } on ArgumentError {
      throw const InvalidBackup(); // An unknown theme
    } on TypeError {
      throw const InvalidBackup(); // A missing or wrong value
    }

    await settings.setServer(server);
    await settings.setThemeMode(theme);
    cart.clear();
    for (final item in items) {
      // Applies the usual limits, whatever quantity the file says
      cart.setQuantity(item.product, item.quantity);
    }
  }
}
