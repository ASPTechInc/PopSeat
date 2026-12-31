// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:popseat/updater/release.dart';
import 'package:popseat/updater/update_settings.dart';
import 'package:popseat/updater/updater.dart';

const _apk = 'pretend this is an APK';

String _release({
  String tag = 'v9.0.0',
  String name = 'PopSeat-v9.0.0-arm64-v8a.apk',
  String? digest,
  int size = _apk.length,
  String url = 'https://github.com/ASPTechInc/PopSeat/releases/download/a.apk',
}) => jsonEncode({
  'tag_name': tag,
  'assets': [
    {'name': 'PopSeat-v9.0.0.aab', 'browser_download_url': url, 'size': 1},
    {
      'name': name,
      'browser_download_url': url,
      'size': size,
      'digest': digest ?? 'sha256:${sha256.convert(utf8.encode(_apk))}',
    },
  ],
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('release', () {
    test('compares versions as numbers', () {
      bool isNewer(String tag, String installed) =>
          Release.parse(_release(tag: tag)).isNewerThan(installed);
      expect(isNewer('v1.10.0', '1.9.9'), isTrue);
      expect(isNewer('v2.0.0', '1.9.9'), isTrue);
      expect(isNewer('v1.0.0', '1.0.0'), isFalse);
      expect(isNewer('v1.0.9', '1.1.0'), isFalse);
    });

    test('chooses the file for the phone', () {
      final release = Release.parse(_release());
      expect(release.apkFor(['arm64-v8a', 'armeabi-v7a']), isNotNull);
      expect(release.apkFor(['armeabi-v7a']), isNull);
    });

    test('ignores files without a checksum and refuses odd versions', () {
      expect(Release.parse(_release(digest: '')).apks, isEmpty);
      expect(() => Release.parse(_release(tag: 'nightly')), throwsException);
    });
  });

  group('updater', () {
    const channel = MethodChannel('com.asptechinc.popseat/updater');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late HttpServer server;
    late Directory temp;
    late String answer;
    late String download;
    late int requests;
    late int statusCode;
    PlatformException? installError;
    late List<String> calls;
    late SharedPreferences store;
    String? installed;
    HttpOverrides? overrides;

    Uri address(String path) =>
        Uri.parse('http://${server.address.host}:${server.port}/$path');

    setUp(() async {
      overrides = HttpOverrides.current;
      // Flutter's tests block all connections; this server is on this computer.
      HttpOverrides.global = null;
      temp = Directory.systemTemp.createTempSync('popseat');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      requests = 0;
      statusCode = HttpStatus.ok;
      installError = null;
      server.listen((request) {
        requests++;
        request.response.statusCode = statusCode;
        request.response.write(
          request.uri.path == '/latest' ? answer : download,
        );
        unawaited(request.response.close());
      });
      download = _apk;
      answer = _release(url: '${address('a.apk')}');
      calls = [];
      installed = null;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        switch (call.method) {
          case 'abis':
            return ['arm64-v8a', 'armeabi-v7a'];
          case 'prepare':
            installed = File(call.arguments as String).readAsStringSync();
            return 7;
          case 'install' when installError != null:
            throw installError!;
        }
        return null;
      });
      SharedPreferences.setMockInitialValues({});
      store = await SharedPreferences.getInstance();
    });

    tearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      HttpOverrides.global = overrides;
      await server.close(force: true);
      temp.deleteSync(recursive: true);
    });

    Updater create({DateTime? now}) {
      final updater = Updater(
        store,
        latestRelease: address('latest'),
        folder: () async => temp,
        now: () => now ?? DateTime(2026, 12, 31),
      );
      addTearDown(updater.dispose);
      return updater;
    }

    test('does nothing unless it is turned on', () async {
      final updater = create();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(updater.isAutomatic, isFalse);
      expect(requests, 0);
      expect(calls, isEmpty);
    });

    test('downloads, checks and installs a new version', () async {
      final updater = create();
      final progress = <double>[];
      updater.addListener(() => progress.add(updater.progress));
      await updater.update();

      expect(updater.status, UpdateStatus.ready);
      expect(updater.version, '9.0.0');
      expect(progress, contains(1));
      expect(installed, _apk);
      expect(temp.listSync(), isEmpty, reason: 'the download is deleted');
      expect(calls, ['abis', 'prepare']);

      await updater.installPrepared();
      expect(calls.last, 'install');
      await updater.installPrepared();
      expect(calls.where((call) => call == 'install'), hasLength(1));
    });

    test('knows when there is nothing new', () async {
      answer = _release(tag: 'v0.0.1');
      final updater = create();
      await updater.update();
      expect(updater.status, UpdateStatus.upToDate);
      expect(requests, 1);
    });

    for (final (name, change) in <(String, void Function())>[
      ('a changed file', () => download = _apk.replaceFirst('p', 'P')),
      ('a longer file', () => download = '$_apk and more'),
      (
        'a file from elsewhere',
        () => answer = _release(url: 'https://example.org/a.apk'),
      ),
      (
        'a huge file',
        () => answer = _release(
          url: '${address('a.apk')}',
          size: 300 * 1024 * 1024,
        ),
      ),
      (
        'no file for this phone',
        () => answer = _release(name: 'PopSeat-v9.0.0-x86_64.apk'),
      ),
      ('an answer that is not a release', () => answer = '{}'),
      ('an answer that is not JSON', () => answer = '<html>'),
    ]) {
      test('refuses $name', () async {
        change();
        final updater = create();
        await updater.update();
        expect(updater.status, UpdateStatus.failed);
        expect(calls, isNot(contains('prepare')));
        expect(temp.listSync(), isEmpty);
      });
    }

    test('says when GitHub refuses', () async {
      statusCode = HttpStatus.forbidden; // Too many requests from one address
      final updater = create();
      await updater.update();
      expect(updater.status, UpdateStatus.failed);
      expect(requests, 1);
    });

    test('says when Android refuses and can try again', () async {
      installError = PlatformException(code: 'install');
      final updater = create();
      await updater.update();
      await updater.installPrepared();
      expect(updater.status, UpdateStatus.failed);

      installError = null;
      await updater.update();
      expect(updater.status, UpdateStatus.ready);
    });

    test('survives being offline', () async {
      final updater = create();
      await server.close(force: true);
      await updater.update();
      expect(updater.status, UpdateStatus.failed);
    });

    test('looks once a day when it is on', () async {
      answer = _release(tag: 'v0.0.1');
      await store.setBool('auto_update', true);
      final day = DateTime(2026, 12, 30, 12);
      final updater = create(now: day);
      await updater.checkIfDue();
      while (updater.isBusy) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(requests, 1);

      final soon = Updater(
        store,
        latestRelease: address('latest'),
        now: () => day.add(const Duration(hours: 23)),
      );
      await soon.checkIfDue();
      expect(requests, 1);
      soon.dispose();

      final later = Updater(
        store,
        latestRelease: address('latest'),
        now: () => day.add(const Duration(hours: 25)),
      );
      while (later.status != UpdateStatus.upToDate) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(requests, 2);
      later.dispose();
    });

    for (final isAutomatic in [true, false]) {
      test(
        'leaving the application installs ${isAutomatic ? 'it' : 'nothing'} if '
        'automatic is $isAutomatic',
        () async {
          final updater = create();
          await updater.update();
          await store.setBool('auto_update', isAutomatic);
          final binding = TestWidgetsFlutterBinding.instance;
          for (final state in [
            AppLifecycleState.resumed,
            AppLifecycleState.inactive,
            AppLifecycleState.hidden,
            AppLifecycleState.paused,
          ]) {
            binding.handleAppLifecycleStateChanged(state);
          }
          await Future<void>.delayed(Duration.zero);
          expect(calls.contains('install'), isAutomatic);
          for (final state in [
            AppLifecycleState.hidden,
            AppLifecycleState.inactive,
            AppLifecycleState.resumed,
          ]) {
            binding.handleAppLifecycleStateChanged(state);
          }
        },
      );
    }

    test('hears from Android that it was not installed', () async {
      final updater = create();
      await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(const MethodCall('failed', 'signature')),
        (_) {},
      );
      expect(updater.status, UpdateStatus.failed);
    });

    testWidgets('can be used from the settings', (tester) async {
      late Updater updater;
      await tester.runAsync(() async => updater = create());
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: UpdateSettings(updater))),
      );
      final toggle = find.byType(SwitchListTile);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);

      await tester.runAsync(() async {
        await tester.tap(find.text('Check for updates'));
        while (updater.status != UpdateStatus.ready) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await tester.pump();
      expect(find.text('Version 9.0.0 is ready.'), findsOneWidget);

      await tester.tap(toggle);
      await tester.pump();
      expect(updater.isAutomatic, isTrue);

      await tester.tap(find.text('Install the update'));
      await tester.pump();
      expect(calls.last, 'install');
    });
  });
}
