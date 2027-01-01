// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

// Project imports:
import 'package:popseat/backup.dart';
import 'package:popseat/cart.dart';
import 'package:popseat/config.dart';
import 'package:popseat/main.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/settings.dart';
import 'package:popseat/updater/update_settings.dart';
import 'package:popseat/updater/updater.dart';

import '../helpers.dart';

void main() {
  setUp(resetApp);

  Future<void> openSettings(WidgetTester tester) async {
    // Tall enough to show the whole page
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tapText(tester, 'Settings');
  }

  Future<void> saveServer(WidgetTester tester, String address) async {
    await tester.enterText(find.byType(TextField), address);
    await tapText(tester, 'Save');
  }

  testWidgets('saves a server and uses its menu', (tester) async {
    OrderServer.client = MockClient((_) async => jsonReply(smallMenu));
    await openSettings(tester);
    cart.add(menu.value.products.first, 1);
    await saveServer(tester, 'orders.example.com/');

    expect(find.text('Order server saved.'), findsOneWidget);
    expect(settings.server, testServer);
    expect(menu.value.products.single.name, 'Nachos');
    expect(cart.isEmpty, isTrue);
  });

  testWidgets('refuses an unencrypted address', (tester) async {
    await openSettings(tester);
    await saveServer(tester, 'http://orders.example.com');
    expect(find.textContaining('starts with https'), findsOneWidget);
    expect(settings.server, isEmpty);
  });

  testWidgets('refuses a server that is not an order server', (tester) async {
    OrderServer.client = MockClient((_) async => http.Response('<html>', 200));
    await openSettings(tester);
    await saveServer(tester, testServer);
    expect(find.textContaining('No PopSeat order server'), findsOneWidget);
    expect(settings.server, isEmpty);
  });

  testWidgets('an empty address brings back the sample menu', (tester) async {
    await tester.runAsync(() => resetApp(saved: {'order_server': testServer}));
    menu.value = const Menu(currency: '€', sections: []);
    await openSettings(tester);
    await tester.enterText(find.byType(TextField), '');
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('Order server removed.'), findsOneWidget);
    expect(settings.server, isEmpty);
    expect(menu.value.currency, '£');
  });

  testWidgets('switches to the dark theme', (tester) async {
    await openSettings(tester);
    Brightness brightness() =>
        Theme.of(tester.element(find.text('Theme'))).brightness;
    expect(brightness(), Brightness.light);
    await tapText(tester, 'Dark');
    expect(brightness(), Brightness.dark);
    await tapText(tester, 'Light');
    expect(brightness(), Brightness.light);
  });

  // Run with --dart-define=FDROID_BUILD=true as well, as CI does
  testWidgets('shows updates only in builds for GitHub', (tester) async {
    final store = (await tester.runAsync(SharedPreferences.getInstance))!;
    updater = Updater(store);
    addTearDown(() {
      updater?.dispose();
      updater = null;
    });
    await openSettings(tester);
    expect(
      find.text('Update automatically'),
      isFdroidBuild ? findsNothing : findsOneWidget,
    );
  });

  group('backups', () {
    late FakeFiles files;
    setUp(() => FilePickerPlatform.instance = files = FakeFiles());

    testWidgets('are saved and restored with a .backup file', (tester) async {
      cart.add(menu.value.products.first, 2);
      await openSettings(tester);
      await tapText(tester, 'Create a backup');
      expect(find.text('Backup saved.'), findsOneWidget);
      expect(files.name, endsWith('.backup'));

      cart.clear();
      files.toPick = files.saved;
      await tapText(tester, 'Restore a backup');
      await tapText(tester, 'Cancel');
      expect(cart.isEmpty, isTrue);

      await tapText(tester, 'Restore a backup');
      await tapText(tester, 'Restore');
      await settleFiles(tester);
      expect(find.text('Backup restored.'), findsOneWidget);
      expect(cart.count, 2);
    });

    testWidgets('that are damaged are refused', (tester) async {
      files.toPick = utf8.encode('holiday photo');
      await openSettings(tester);
      await tapText(tester, 'Restore a backup');
      await tapText(tester, 'Restore');
      expect(find.textContaining('not a PopSeat backup'), findsOneWidget);
    });

    testWidgets('from a newer application are refused', (tester) async {
      files.toPick = utf8.encode('{"format": "popseat-backup", "version": 2}');
      await openSettings(tester);
      await tapText(tester, 'Restore a backup');
      await tapText(tester, 'Restore');
      expect(find.textContaining('needs a newer version'), findsOneWidget);
    });

    testWidgets('that are too large are not read', (tester) async {
      files.toPick = Uint8List(Backup.maxBytes + 1);
      await openSettings(tester);
      await tapText(tester, 'Restore a backup');
      await tapText(tester, 'Restore');
      expect(find.textContaining('not a PopSeat backup'), findsOneWidget);
    });

    testWidgets('bring back the server and its menu', (tester) async {
      await tester.runAsync(() => settings.setServer(testServer));
      files.toPick = Backup.create();
      await tester.runAsync(resetApp);
      OrderServer.client = MockClient((_) async => jsonReply(smallMenu));
      await openSettings(tester);
      await tapText(tester, 'Restore a backup');
      await tapText(tester, 'Restore');
      await settleFiles(tester);
      expect(settings.server, testServer);
      final address = tester.widget<TextField>(find.byType(TextField));
      expect(address.controller!.text, testServer);
      expect(menu.value.products.single.name, 'Nachos');
    });

    testWidgets('say when the phone cannot save or read', (tester) async {
      files.error = PlatformException(code: 'no_space');
      await openSettings(tester);
      await tapText(tester, 'Create a backup');
      expect(find.text('The backup could not be saved.'), findsOneWidget);
      await tapText(tester, 'Restore a backup');
      expect(find.text('The backup could not be read.'), findsOneWidget);
    });

    testWidgets('can be cancelled', (tester) async {
      files.cancelsSaving = true;
      await openSettings(tester);
      await tapText(tester, 'Create a backup');
      await tapText(tester, 'Restore a backup'); // Nothing is picked
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  group('about', () {
    late FakeLauncher launcher;
    setUp(() => UrlLauncherPlatform.instance = launcher = FakeLauncher());

    testWidgets('shows documents inside the application', (tester) async {
      await openSettings(tester);
      for (final (title, words) in [
        ("What's new", 'Version $appVersion (installed)'),
        ('Privacy policy', 'Summary'),
        ('Licence', 'Copyright (c) 2026-2027 ASPTechnologies Incorporation'),
      ]) {
        await tapText(tester, title);
        await settleFiles(tester);
        expect(find.textContaining(words), findsWidgets, reason: title);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(launcher.opened, isEmpty);
    });

    testWidgets('lists the licences in British English', (tester) async {
      await openSettings(tester);
      await tapText(tester, 'Open source licences');
      expect(find.text('Licences'), findsOneWidget);
      expect(find.text('Licenses'), findsNothing);
    });

    testWidgets('opens only the source code and problems on the web', (
      tester,
    ) async {
      await openSettings(tester);
      expect(find.byIcon(Icons.open_in_new), findsNWidgets(2));
      await tapText(tester, 'Source code');
      await tapText(tester, 'Report a problem');
      expect(launcher.opened, [
        'https://github.com/ASPTechInc/PopSeat',
        'https://github.com/ASPTechInc/PopSeat/issues',
      ]);
    });

    testWidgets('copies a link when there is no browser', (tester) async {
      launcher.works = false;
      Object? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') copied = call.arguments;
          return null;
        },
      );
      await openSettings(tester);
      await tapText(tester, 'Source code');
      expect(find.textContaining('Link copied'), findsOneWidget);
      expect(copied, {'text': repository});

      copied = null;
      launcher.error = PlatformException(code: 'ACTIVITY_NOT_FOUND');
      await tapText(tester, 'Source code');
      expect(copied, {'text': repository});
    });
  });

  test(
    'includes the licences of the application, drawings and fonts',
    () async {
      final entries = await bundledLicences().toList();
      expect(entries.map((entry) => entry.packages.single), [
        'PopSeat',
        'Noto Emoji (drawings)',
        'Poppins and Pacifico (fonts)',
      ]);
      for (final LicenseEntry entry in entries) {
        expect(entry.paragraphs, isNotEmpty);
      }
    },
  );
}
