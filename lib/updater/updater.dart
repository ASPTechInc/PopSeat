// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:popseat/config.dart';
import 'package:popseat/updater/release.dart';

enum UpdateStatus { idle, checking, upToDate, downloading, ready, failed }

/// Updates the application from its GitHub releases, if the user turned that
/// on.
///
/// This is left out of F-Droid builds (see [isFdroidBuild]).
class Updater with ChangeNotifier {
  Updater(
    this._store, {
    Uri? latestRelease,
    this._folder = getTemporaryDirectory,
    this._now = DateTime.now,
  }) : _latestRelease = latestRelease ?? Uri.parse(_gitHub) {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'failed') return;
      debugPrint('Update not installed: ${call.arguments}');
      _set(UpdateStatus.failed);
    });
    unawaited(checkIfDue());
  }

  static const _channel = MethodChannel('com.asptechinc.popseat/updater');
  static const _gitHub =
      'https://api.github.com/repos/ASPTechInc/PopSeat/releases/latest';
  static const _autoKey = 'auto_update';
  static const _checkedKey = 'last_update_check';
  static const _pause = Duration(days: 1);
  static const _maxBytes = 200 * 1024 * 1024;

  final SharedPreferences _store;
  final Uri _latestRelease;
  final Future<Directory> Function() _folder;
  final DateTime Function() _now;

  AppLifecycleListener? _lifecycle;
  UpdateStatus _status = UpdateStatus.idle;
  double _progress = 0;
  String? _version;
  int? _session;
  bool _isDisposed = false;

  UpdateStatus get status => _status;

  /// How much is downloaded, from 0 to 1.
  double get progress => _progress;

  /// The version that is being downloaded or is ready.
  String? get version => _version;

  bool get isBusy =>
      _status == UpdateStatus.checking || _status == UpdateStatus.downloading;

  /// Whether to look for updates once a day and install them. Off by default.
  bool get isAutomatic => _store.getBool(_autoKey) ?? false;

  set isAutomatic(bool value) {
    unawaited(_store.setBool(_autoKey, value));
    notifyListeners();
    if (value) unawaited(update());
  }

  /// Looks for an update if that is on and the last time was over a day ago.
  Future<void> checkIfDue() async {
    if (!isAutomatic) return;
    final last = DateTime.tryParse(_store.getString(_checkedKey) ?? '');
    final now = _now();
    // A date in the future means that the clock was changed.
    if (last != null && !last.isAfter(now) && now.difference(last) < _pause) {
      return;
    }
    await update();
  }

  /// Looks for a newer version, then downloads and checks it. It is installed
  /// by [installPrepared].
  Future<void> update() async {
    if (isBusy || _status == UpdateStatus.ready) return;
    _set(UpdateStatus.checking);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..userAgent = appName;
    File? apk;
    try {
      final release = Release.parse(await _read(client, _latestRelease));
      // Only a check that got an answer counts, so a phone that was offline
      // tries again the next time the application starts
      await _store.setString(_checkedKey, _now().toIso8601String());
      if (!release.isNewerThan(appVersion)) {
        _set(UpdateStatus.upToDate);
        return;
      }
      final abis = await _channel.invokeListMethod<String>('abis');
      final file = release.apkFor(abis ?? []);
      if (file == null) throw const FormatException('No file for this phone');
      // Nothing is downloaded from anywhere else, whatever the answer says.
      if (file.url.origin != _downloads.origin ||
          !file.url.path.startsWith(_downloads.path)) {
        throw FormatException('Unexpected address', file.url);
      }

      _version = release.version;
      _progress = 0;
      _set(UpdateStatus.downloading);
      apk = File('${(await _folder()).path}/update.apk');
      await _download(client, file, apk);
      _session = await _channel.invokeMethod<int>('prepare', apk.path);
      _lifecycle ??= AppLifecycleListener(
        // Installing closes the application, so an automatic update waits until
        // the user leaves it.
        onPause: () {
          if (isAutomatic) unawaited(installPrepared());
        },
        // Android's question can only be shown while the application is open.
        onResume: () => unawaited(_channel.invokeMethod<void>('ask')),
      );
      _set(UpdateStatus.ready);
    } on Exception catch (error) {
      debugPrint('No update: $error');
      _set(UpdateStatus.failed);
    } on TypeError catch (error) {
      debugPrint('Not a release: $error');
      _set(UpdateStatus.failed);
    } finally {
      client.close(force: true);
      if (apk != null && apk.existsSync()) await apk.delete();
    }
  }

  /// Installs the update that is ready. Android may ask the user to agree.
  Future<void> installPrepared() async {
    final session = _session;
    if (session == null) return;
    // Android accepts each session only once, so a second tap does nothing
    _session = null;
    try {
      await _channel.invokeMethod<void>('install', session);
      _set(UpdateStatus.idle);
    } on PlatformException catch (error) {
      debugPrint('Update not installed: $error');
      _set(UpdateStatus.failed);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _channel.setMethodCallHandler(null);
    _lifecycle?.dispose();
    super.dispose();
  }

  /// Where updates may be downloaded from. Tests use a separate server.
  Uri get _downloads => _latestRelease.host == 'api.github.com'
      ? Uri.parse('$repository/releases/download/')
      : _latestRelease.resolve('/');

  Future<String> _read(HttpClient client, Uri url) async {
    final response = await _get(client, url);
    return utf8.decodeStream(response).timeout(const Duration(seconds: 30));
  }

  Future<HttpClientResponse> _get(HttpClient client, Uri url) async {
    final request = await client.getUrl(url);
    // Without a limit, a server that never answers would keep this waiting
    final response = await request.close().timeout(const Duration(seconds: 30));
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Status ${response.statusCode}', uri: url);
    }
    return response;
  }

  Future<void> _download(HttpClient client, UpdateFile file, File apk) async {
    if (file.size > _maxBytes) throw const FormatException('Too large');
    final response = await _get(client, file.url);
    final output = apk.openWrite();
    var received = 0;
    try {
      await for (final bytes in response.timeout(const Duration(minutes: 1))) {
        received += bytes.length;
        if (received > file.size) throw const FormatException('Too long');
        output.add(bytes);
        final progress = received / file.size;
        // Redraw once per percent, not for every piece that arrives
        if (progress - _progress >= 0.01) {
          _progress = progress;
          _notify();
        }
      }
    } finally {
      await output.close();
    }
    final checksum = await sha256.bind(apk.openRead()).first;
    if (checksum.toString() != file.sha256) {
      throw const FormatException('The checksum does not match');
    }
  }

  void _set(UpdateStatus status) {
    _status = status;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }
}
