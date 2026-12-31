// SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
// SPDX-License-Identifier: MIT

// Dart imports:
import 'dart:convert';

/// A file that can be installed.
class UpdateFile {
  const UpdateFile({
    required this.url,
    required this.size,
    required this.sha256,
  });

  final Uri url;
  final int size;

  /// The checksum that GitHub calculated when the file was uploaded.
  final String sha256;
}

/// A published version of the application.
class Release {
  const Release({required this.version, required this.apks});

  /// Reads the answer of GitHub's `releases/latest`. Throws if it is not one.
  factory Release.parse(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    final version = (json['tag_name'] as String).replaceFirst('v', '');
    if (!RegExp(r'^\d+\.\d+\.\d+$').hasMatch(version)) {
      throw FormatException('Unknown version', version);
    }
    final apks = <String, UpdateFile>{};
    for (final asset
        in (json['assets'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      final checksum = RegExp(r'^sha256:([0-9a-f]{64})$')
          .firstMatch(asset['digest'] as String? ?? '')?[1];
      // Without a checksum the download cannot be checked, so it is ignored
      final abi = RegExp(r'-(arm64-v8a|armeabi-v7a|x86_64)\.apk$')
          .firstMatch(asset['name'] as String)?[1];
      if (checksum == null || abi == null) continue;
      apks[abi] = UpdateFile(
        url: Uri.parse(asset['browser_download_url'] as String),
        size: asset['size'] as int,
        sha256: checksum,
      );
    }
    return Release(version: version, apks: apks);
  }

  /// For example `1.2.0`.
  final String version;

  /// The APKs by processor type.
  final Map<String, UpdateFile> apks;

  /// Compares number by number, because as text 1.10.0 comes before 1.9.0.
  bool isNewerThan(String installed) {
    final mine = version.split('.').map(int.parse).toList();
    final other = installed.split('.').map(int.parse).toList();
    for (final (index, number) in mine.indexed) {
      if (number != other[index]) return number > other[index];
    }
    return false;
  }

  /// The best file for a phone that supports [abis], best first.
  UpdateFile? apkFor(List<String> abis) =>
      abis.map((abi) => apks[abi]).nonNulls.firstOrNull;
}
