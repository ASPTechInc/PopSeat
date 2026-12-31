// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

// Project imports:
import 'package:popseat/cart.dart';
import 'package:popseat/main.dart';
import 'package:popseat/menu.dart';
import 'package:popseat/order_server.dart';
import 'package:popseat/settings.dart';

const String testServer = 'https://orders.example.com';

/// Starts every test from a fresh application, without a network.
Future<void> resetApp({Map<String, Object> saved = const {}}) async {
  // A load that a widget test started may never finish, so start again
  rootBundle.clear();
  SharedPreferences.setMockInitialValues(saved);
  await settings.load();
  await loadSampleMenu();
  cart.clear();
  seatNumber = '';
  OrderServer.client = MockClient(
    (request) async => throw http.ClientException('No network in tests'),
  );
}

http.Response jsonReply(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

/// A menu with one product, unlike the sample.
const Map<String, Object> smallMenu = {
  'currency': '€',
  'website': 'https://cinema.example.com/',
  'sections': [
    {
      'tab': 'combos',
      'title': 'Specials',
      'items': [
        {'name': 'Nachos', 'price': 4.5, 'image': 'no_such_drawing'},
      ],
    },
  ],
};

/// Enters seat A12 and waits for the menu.
Future<void> openDashboard(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.enterText(find.byType(TextField), 'A12');
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

/// Waits for files to load, which the simulated clock of a test cannot do.
Future<void> settleFiles(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> tapTooltip(WidgetTester tester, String tooltip) async {
  await tester.ensureVisible(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

/// Stands in for the phone's file screens.
class FakeFiles extends FilePickerPlatform {
  String? name;
  Uint8List? saved;
  Uint8List? toPick;

  /// Set to act like a full or removed memory card.
  Exception? error;
  bool cancelsSaving = false;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    if (error != null) throw error!;
    if (cancelsSaving) return null;
    name = fileName;
    saved = bytes;
    return Uri.file('/backup');
  }

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    if (error != null) throw error!;
    return toPick == null ? null : _PickedFile(toPick!);
  }
}

/// Records the links the application opens.
class FakeLauncher extends UrlLauncherPlatform {
  final List<String> opened = [];
  bool works = true;

  /// Android throws this when no application can open a link.
  PlatformException? error;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    if (error != null) throw error!;
    opened.add(url);
    return works;
  }
}

final class _PickedFile extends PlatformFile {
  _PickedFile(this._bytes);

  final Uint8List _bytes;

  @override
  Future<int?> length() async => _bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
